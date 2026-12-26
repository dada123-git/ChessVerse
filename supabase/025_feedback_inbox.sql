-- ChessRegent 025: Posteingang für Rückmeldungen in der App (nur Besitzer).
-- Ausführen im Supabase-SQL-Editor, nach 022 (021 und 022 müssen da sein).
-- Kann gefahrlos mehrmals ausgeführt werden.
--
-- Die Tabelle feedback bleibt für alle gesperrt. Lesen, abhaken und löschen
-- geht nur über diese Funktionen, und nur mit dem Besitzer-Konto (is_admin).

create or replace function public.admin_feedback_list()
returns table (
  id bigint, created_at timestamptz, username text, name text, kind text,
  message text, stars int, app_version text, device text, done boolean
) language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_admin() then
    raise exception 'Nur der Besitzer.' using errcode = '42501';
  end if;
  return query
    select f.id, f.created_at, p.username::text, f.name, f.kind,
           f.message, f.stars, f.app_version, f.device, f.done
      from public.feedback f
      left join public.profiles p on p.id = f.user_id
     order by f.done, f.created_at desc
     limit 500;
end $$;

-- Anzahl der offenen Rückmeldungen (für die rote Zahl).
create or replace function public.admin_feedback_open()
returns int language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_admin() then
    raise exception 'Nur der Besitzer.' using errcode = '42501';
  end if;
  return (select count(*)::int from public.feedback f where not f.done);
end $$;

create or replace function public.admin_feedback_done(p_id bigint, p_done boolean)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then
    raise exception 'Nur der Besitzer.' using errcode = '42501';
  end if;
  update public.feedback set done = coalesce(p_done, true) where id = p_id;
end $$;

create or replace function public.admin_feedback_delete(p_id bigint)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then
    raise exception 'Nur der Besitzer.' using errcode = '42501';
  end if;
  delete from public.feedback where id = p_id;
end $$;

revoke all on function public.admin_feedback_list() from public, anon;
revoke all on function public.admin_feedback_open() from public, anon;
revoke all on function public.admin_feedback_done(bigint, boolean) from public, anon;
revoke all on function public.admin_feedback_delete(bigint) from public, anon;
grant execute on function public.admin_feedback_list() to authenticated;
grant execute on function public.admin_feedback_open() to authenticated;
grant execute on function public.admin_feedback_done(bigint, boolean) to authenticated;
grant execute on function public.admin_feedback_delete(bigint) to authenticated;

-- Kontrolle: zeigt, wie viele Rückmeldungen schon da sind.
select count(*) as rueckmeldungen, count(*) filter (where not done) as offen from public.feedback;
