-- ChessRegent 021: Besitzer-Konto (Admin) und Premium verschenken.
-- Ausführen im Supabase-SQL-Editor, nach 020.
--
-- - profiles.is_admin: nur hier per SQL setzbar, NICHT aus der App.
-- - Das Konto mit dem Login-Namen „David Owner“ wird Besitzer.
-- - admin_grant_premium: nur Besitzer dürfen anderen Spielern Premium geben
--   (trägt einen Eintrag in purchases ein, store 'web', order_id 'gift-…').
-- - my_entitlements liefert für Besitzer zusätzlich „owner“.

alter table public.profiles add column if not exists is_admin boolean not null default false;

-- Sicherheit: is_admin darf niemand selbst ändern (Spalten-Rechte).
revoke update (is_admin) on public.profiles from anon, authenticated;

update public.profiles set is_admin = true where lower(username) = 'david owner';

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce((select is_admin from profiles where id = auth.uid()), false);
$$;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to authenticated;

-- Premium schenken. p_name: Login-Name (oder Freundescode).
-- p_months: 1, 12 oder 0 (= für immer). Liefert den Namen des Empfängers.
create or replace function public.admin_grant_premium(p_name text, p_months int default 0)
returns text language plpgsql security definer set search_path = public as $$
declare
  target profiles%rowtype;
begin
  if not public.is_admin() then
    raise exception 'Nur der Besitzer darf Premium verschenken.' using errcode = '42501';
  end if;
  if p_months is null or p_months not in (0, 1, 12) then
    raise exception 'Dauer: 1, 12 oder 0 (für immer)';
  end if;
  select * into target from profiles
   where lower(username) = lower(trim(p_name))
      or friend_code = upper(trim(p_name))
   limit 1;
  if target.id is null then
    raise exception 'Spieler nicht gefunden: %', p_name;
  end if;
  insert into purchases (user_id, product_id, store, order_id, expires_at)
  values (
    target.id,
    case when p_months = 1 then 'premium_month' else 'premium_year' end,
    'web',
    'gift-' || gen_random_uuid()::text,
    case when p_months = 0 then null else now() + make_interval(months => p_months) end
  );
  return coalesce(target.username, target.name);
end $$;
revoke all on function public.admin_grant_premium(text, int) from public, anon;
grant execute on function public.admin_grant_premium(text, int) to authenticated;
