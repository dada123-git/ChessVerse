-- ChessVerse 019: Konto mit E-Mail, Login-Name und Spielstand in der Cloud.
-- Ausführen im Supabase-SQL-Editor, nach 018.
--
-- - profiles.username: eindeutiger Login-Name (3–20 Zeichen: Buchstaben,
--   Ziffern, _), Groß/klein egal. Gäste haben keinen (null).
-- - profiles.skill: Spielstärke laut Anmeldung (beginner/improver/advanced).
-- - cloud_saves: Spielstand (gleiches Format wie die Datensicherung), nur
--   für den Besitzer lesbar und schreibbar. Wird beim Konto-Löschen mit
--   gelöscht (über profiles).

alter table public.profiles add column if not exists username text;
alter table public.profiles add column if not exists skill text;

alter table public.profiles drop constraint if exists profiles_username_format;
alter table public.profiles add constraint profiles_username_format
  check (username is null or username ~ '^[A-Za-z0-9_]{3,20}$');

alter table public.profiles drop constraint if exists profiles_skill_values;
alter table public.profiles add constraint profiles_skill_values
  check (skill is null or skill in ('beginner', 'improver', 'advanced'));

create unique index if not exists profiles_username_unique
  on public.profiles (lower(username));

grant update (username, skill) on public.profiles to authenticated;

-- Ist der Login-Name noch frei? (eigener Name zählt als frei)
create or replace function public.username_available(p_name text)
returns boolean language sql stable security definer set search_path = public as $$
  select not exists (
    select 1 from profiles
     where lower(username) = lower(trim(p_name))
       and id <> coalesce(auth.uid(), '00000000-0000-0000-0000-000000000000'::uuid)
  );
$$;
revoke all on function public.username_available(text) from public;
grant execute on function public.username_available(text) to anon, authenticated;

create table if not exists public.cloud_saves (
  user_id uuid primary key default auth.uid()
    references public.profiles (id) on delete cascade,
  data text not null check (char_length(data) <= 5000000),
  app_version text not null default '',
  updated_at timestamptz not null default now()
);

alter table public.cloud_saves enable row level security;

drop policy if exists "eigener spielstand lesen" on public.cloud_saves;
create policy "eigener spielstand lesen" on public.cloud_saves
  for select to authenticated using (user_id = auth.uid());

drop policy if exists "eigener spielstand anlegen" on public.cloud_saves;
create policy "eigener spielstand anlegen" on public.cloud_saves
  for insert to authenticated with check (user_id = auth.uid());

drop policy if exists "eigener spielstand aendern" on public.cloud_saves;
create policy "eigener spielstand aendern" on public.cloud_saves
  for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

revoke all on public.cloud_saves from anon, authenticated;
grant select, insert, update on public.cloud_saves to authenticated;

-- Zeitstempel beim Ändern setzen.
create or replace function public.cloud_saves_touch()
returns trigger language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end $$;

drop trigger if exists cloud_saves_touch on public.cloud_saves;
create trigger cloud_saves_touch before insert or update on public.cloud_saves
  for each row execute function public.cloud_saves_touch();
