-- ChessVerse 017: Käufe (Shop). Ausführen im Supabase-SQL-Editor, nach 016.
-- Sicherheit: Die App darf Käufe nur LESEN. Eintragen darf nur der Server
-- (spätere Edge Function mit Store-Prüfung, service_role). So kann niemand
-- Käufe fälschen. Kein Geheimschlüssel gehört in die App.

create table if not exists public.purchases (
  id           bigserial primary key,
  user_id      uuid not null references auth.users(id) on delete cascade,
  product_id   text not null check (char_length(product_id) between 1 and 40),
  store        text not null check (store in ('google', 'apple', 'web')),
  order_id     text not null unique,
  purchased_at timestamptz not null default now(),
  expires_at   timestamptz,
  status       text not null default 'active'
               check (status in ('active', 'refunded', 'cancelled')),
  verified_at  timestamptz not null default now()
);

create index if not exists purchases_user_idx on public.purchases (user_id);

alter table public.purchases enable row level security;

drop policy if exists purchases_read_own on public.purchases;
create policy purchases_read_own on public.purchases
  for select using (auth.uid() = user_id);

-- Keine Policy für insert/update/delete: nur service_role darf schreiben.
revoke insert, update, delete on public.purchases from anon, authenticated;
grant select on public.purchases to authenticated;

-- Aktive Freischaltungen des angemeldeten Spielers.
create or replace function public.my_entitlements()
returns table (product_id text, order_id text, purchased_at timestamptz, expires_at timestamptz)
language sql stable security invoker set search_path = public as $$
  select p.product_id, p.order_id, p.purchased_at, p.expires_at
  from public.purchases p
  where p.user_id = auth.uid()
    and p.status = 'active'
    and (p.expires_at is null or p.expires_at > now())
  order by p.purchased_at;
$$;

revoke all on function public.my_entitlements() from public, anon;
grant execute on function public.my_entitlements() to authenticated;
