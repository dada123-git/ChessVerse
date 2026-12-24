-- ChessRegent 022: Rückmeldungen der Tester ("Rückmeldung geben").
-- Ausführen im Supabase-SQL-Editor, nach 021.
-- Jeder darf schreiben (auch Gäste ohne Konto), aber NIEMAND kann über die App
-- lesen. Du liest sie im Supabase-Dashboard: Table Editor -> feedback.

create table if not exists public.feedback (
  id         bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  user_id    uuid,
  name       text,
  kind       text not null check (kind in ('bug', 'idea', 'praise', 'other')),
  message    text not null,
  stars      int check (stars between 1 and 5),
  app_version text,
  device     text,
  done       boolean not null default false
);

alter table public.feedback enable row level security;
-- Keine Policies: direkter Zugriff über die App ist gesperrt, nur per RPC.
revoke all on public.feedback from anon, authenticated;

create or replace function public.send_feedback(
  p_kind text,
  p_message text,
  p_stars int default null,
  p_name text default null,
  p_version text default null,
  p_device text default null
) returns void language plpgsql security definer set search_path = public as $$
declare msg text := btrim(coalesce(p_message, ''));
begin
  if length(msg) < 3 then raise exception 'Bitte schreib etwas mehr.'; end if;
  if length(msg) > 2000 then raise exception 'Text zu lang (max. 2000 Zeichen).'; end if;
  if p_kind not in ('bug', 'idea', 'praise', 'other') then raise exception 'Unbekannte Art'; end if;
  -- Einfacher Schutz gegen Überflutung.
  if (select count(*) from public.feedback where created_at > now() - interval '1 hour') >= 200 then
    raise exception 'Gerade kommen zu viele Rückmeldungen. Bitte später nochmal.';
  end if;
  insert into public.feedback (user_id, name, kind, message, stars, app_version, device)
  values (auth.uid(), left(btrim(p_name), 40), p_kind, msg,
          case when p_stars between 1 and 5 then p_stars end,
          left(p_version, 40), left(p_device, 200));
end $$;

revoke all on function public.send_feedback(text, text, int, text, text, text) from public;
grant execute on function public.send_feedback(text, text, int, text, text, text) to anon, authenticated;
