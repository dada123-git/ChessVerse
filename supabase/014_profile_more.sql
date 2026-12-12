-- ChessVerse – Online, Teil 14: schöneres Spielerprofil.
-- Nach 001 bis 013 einmal im Supabase-SQL-Editor ausführen (Run).
--
-- Neu im Profil: Symbol (Schachfigur), kurzer Text über sich (bis 140 Zeichen),
-- Lieblingseröffnung (ID aus der Bibliothek). Land und Farbe gab es schon.

alter table public.profiles add column if not exists avatar text not null default ''
  check (avatar in ('', 'king', 'queen', 'rook', 'bishop', 'knight', 'pawn'));
alter table public.profiles add column if not exists bio text not null default ''
  check (char_length(bio) <= 140);
alter table public.profiles add column if not exists favorite_opening text not null default ''
  check (favorite_opening ~ '^[a-z0-9_]{0,32}$');

-- Farbe: nur die 6 Farben der App (Index 0–5).
do $$ begin
  alter table public.profiles add constraint profiles_avatar_color_check
    check (avatar_color is null or avatar_color between 0 and 5);
exception when others then null; end $$;

grant update (avatar, bio, favorite_opening) on public.profiles to authenticated;
