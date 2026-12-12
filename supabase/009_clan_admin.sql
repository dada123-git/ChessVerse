-- ChessVerse – Online, Teil 9: Clan-Verwaltung.
-- Nach 001 bis 008 einmal im Supabase-SQL-Editor ausführen (Run).
--
-- Anführer: Offiziere ernennen/zurückstufen, Anführer übergeben, Clan bearbeiten.
-- Anführer und Offiziere: Mitglieder entfernen (Offiziere nur einfache Mitglieder).
-- Verlässt der Anführer den Clan, übernimmt der dienstälteste Offizier
-- (sonst das dienstälteste Mitglied). Ist niemand mehr da, wird der Clan gelöscht.

-- Rolle eines Mitglieds ändern (nur Anführer).
create or replace function public.set_clan_role(p_player uuid, p_role text)
returns void language plpgsql security definer set search_path = public as $$
declare mine record;
begin
  select * into mine from public._my_clan_role();
  if mine.role is distinct from 'leader' then raise exception 'Nur der Anführer kann Rollen vergeben'; end if;
  if p_role not in ('officer', 'member') then raise exception 'Ungültige Rolle'; end if;
  if p_player = auth.uid() then raise exception 'Nicht die eigene Rolle'; end if;
  update clan_members set role = p_role where player_id = p_player and clan_id = mine.clan;
  if not found then raise exception 'Nicht in deinem Clan'; end if;
end $$;

-- Mitglied entfernen.
create or replace function public.kick_clan_member(p_player uuid)
returns void language plpgsql security definer set search_path = public as $$
declare mine record; target text;
begin
  select * into mine from public._my_clan_role();
  if mine.role not in ('leader', 'officer') then raise exception 'Keine Berechtigung'; end if;
  if p_player = auth.uid() then raise exception 'Zum Austreten „Clan verlassen“ nutzen'; end if;
  select role into target from clan_members where player_id = p_player and clan_id = mine.clan;
  if target is null then raise exception 'Nicht in deinem Clan'; end if;
  if target = 'leader' or (mine.role = 'officer' and target = 'officer') then
    raise exception 'Keine Berechtigung';
  end if;
  delete from clan_members where player_id = p_player and clan_id = mine.clan;
end $$;

-- Anführer an ein anderes Mitglied übergeben (der alte wird Offizier).
create or replace function public.transfer_clan(p_player uuid)
returns void language plpgsql security definer set search_path = public as $$
declare mine record;
begin
  select * into mine from public._my_clan_role();
  if mine.role is distinct from 'leader' then raise exception 'Nur der Anführer'; end if;
  if p_player = auth.uid() then raise exception 'Du bist schon Anführer'; end if;
  update clan_members set role = 'leader' where player_id = p_player and clan_id = mine.clan;
  if not found then raise exception 'Nicht in deinem Clan'; end if;
  update clan_members set role = 'officer' where player_id = auth.uid();
  update clans set owner_id = p_player where id = mine.clan;
end $$;

-- Clan verlassen (mit Nachfolge-Regel).
create or replace function public.leave_clan()
returns void language plpgsql security definer set search_path = public as $$
declare mine record; heir uuid;
begin
  select * into mine from public._my_clan_role();
  if mine.clan is null then return; end if;
  delete from clan_members where player_id = auth.uid();
  if mine.role = 'leader' then
    select player_id into heir from clan_members where clan_id = mine.clan
      order by (role = 'officer') desc, joined_at limit 1;
    if heir is null then
      delete from clans where id = mine.clan;
    else
      update clan_members set role = 'leader' where player_id = heir;
      update clans set owner_id = heir where id = mine.clan;
    end if;
  end if;
end $$;

-- Motto, Farbe und offen/geschlossen ändern (nur Anführer).
create or replace function public.update_clan(p_motto text, p_color integer, p_open boolean)
returns public.clans language plpgsql security definer set search_path = public as $$
declare mine record; c public.clans;
begin
  select * into mine from public._my_clan_role();
  if mine.role is distinct from 'leader' then raise exception 'Nur der Anführer'; end if;
  if char_length(coalesce(p_motto, '')) > 80 then raise exception 'Motto höchstens 80 Zeichen'; end if;
  update clans set motto = coalesce(trim(p_motto), ''), color = p_color, open = p_open
    where id = mine.clan returning * into c;
  return c;
end $$;

grant execute on function public.set_clan_role(uuid, text), public.kick_clan_member(uuid),
  public.transfer_clan(uuid), public.leave_clan(), public.update_clan(text, integer, boolean)
  to authenticated;
revoke execute on function public.set_clan_role(uuid, text), public.kick_clan_member(uuid),
  public.transfer_clan(uuid), public.leave_clan(), public.update_clan(text, integer, boolean)
  from anon, public;
