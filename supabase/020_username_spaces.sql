-- ChessVerse 020: Login-Name mit Leerzeichen und Umlauten.
-- Ausführen im Supabase-SQL-Editor, nach 019.
-- Erlaubt: Buchstaben (auch Umlaute, ß, é …), Ziffern, Leerzeichen, _ . -
-- 3–20 Zeichen, kein Leerzeichen am Anfang/Ende, keine zwei hintereinander.
-- Groß/klein zählt weiterhin als gleich („David Owner“ = „david owner“).

alter table public.profiles drop constraint if exists profiles_username_format;
alter table public.profiles add constraint profiles_username_format
  check (
    username is null or (
      username ~ '^[A-Za-z0-9À-ÖØ-öø-ÿ_ .-]{3,20}$'
      and username = btrim(username)
      and position('  ' in username) = 0
    )
  );
