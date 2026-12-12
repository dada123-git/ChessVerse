-- ChessVerse – Online, Teil 13: Rätsel-Rangliste.
-- Nach 001 bis 012 einmal im Supabase-SQL-Editor ausführen (Run).
--
-- Die Rätsel laufen in der App (offline). Die App meldet ihre Bestwerte
-- (Rätsel-Wertung, gelöste Rätsel, Rekord der Zeit-Challenge) an den Server.
-- Lesen dürfen alle angemeldeten Spieler, schreiben nur per RPC (eigene Zeile).

create table if not exists public.puzzle_scores (
  player_id uuid primary key references public.profiles (id) on delete cascade,
  rating integer not null default 1000 check (rating between 400 and 3500),
  best_rating integer not null default 1000 check (best_rating between 400 and 3500),
  solved integer not null default 0 check (solved between 0 and 1000000),
  rush_best integer not null default 0 check (rush_best between 0 and 300),
  updated_at timestamptz not null default now()
);
create index if not exists puzzle_scores_rating on public.puzzle_scores (rating desc);
create index if not exists puzzle_scores_rush on public.puzzle_scores (rush_best desc);

alter table public.puzzle_scores enable row level security;
drop policy if exists "raetsel lesen" on public.puzzle_scores;
create policy "raetsel lesen" on public.puzzle_scores for select to authenticated using (true);
revoke all on public.puzzle_scores from anon, authenticated;
grant select on public.puzzle_scores to authenticated;

-- Eigene Werte melden. Höchstens alle 5 Sekunden; Werte werden auf
-- erlaubte Bereiche begrenzt, gelöste Rätsel und Rekorde sinken nie.
create or replace function public.submit_puzzle_score(
  p_rating integer, p_best integer, p_solved integer, p_rush integer)
returns public.puzzle_scores language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); s public.puzzle_scores;
begin
  if me is null then raise exception 'Nicht angemeldet'; end if;
  select * into s from puzzle_scores where player_id = me;
  if s.player_id is not null and s.updated_at > now() - interval '5 seconds' then
    return s;
  end if;
  insert into puzzle_scores as t (player_id, rating, best_rating, solved, rush_best, updated_at)
  values (me, least(greatest(p_rating, 400), 3500), least(greatest(p_best, p_rating, 400), 3500),
          least(greatest(p_solved, 0), 1000000), least(greatest(p_rush, 0), 300), now())
  on conflict (player_id) do update set
    rating = excluded.rating,
    best_rating = greatest(t.best_rating, excluded.best_rating),
    solved = greatest(t.solved, excluded.solved),
    rush_best = greatest(t.rush_best, excluded.rush_best),
    updated_at = now()
  returning * into s;
  return s;
end $$;

-- Rangliste: p_by = 'rating' (Rätsel-Wertung) oder 'rush' (Zeit-Challenge),
-- p_friends = nur Freunde und man selbst.
create or replace function public.puzzle_ranking(
  p_by text default 'rating', p_friends boolean default false, p_limit integer default 50)
returns table (player_id uuid, name text, rating integer, best_rating integer,
               solved integer, rush_best integer)
language sql stable security definer set search_path = public as $$
  select s.player_id, pr.name, s.rating, s.best_rating, s.solved, s.rush_best
    from puzzle_scores s join profiles pr on pr.id = s.player_id
   where (case when p_by = 'rush' then s.rush_best > 0 else s.solved > 0 end)
     and (not p_friends or s.player_id = auth.uid() or exists (
           select 1 from friendships f
            where f.status = 'accepted'
              and ((f.requester = auth.uid() and f.addressee = s.player_id)
                or (f.addressee = auth.uid() and f.requester = s.player_id))))
   order by case when p_by = 'rush' then s.rush_best else s.rating end desc,
            s.solved desc, s.updated_at
   limit least(greatest(p_limit, 1), 100);
$$;

grant execute on function public.submit_puzzle_score(integer, integer, integer, integer),
  public.puzzle_ranking(text, boolean, integer) to authenticated;
revoke execute on function public.submit_puzzle_score(integer, integer, integer, integer),
  public.puzzle_ranking(text, boolean, integer) from anon, public;
