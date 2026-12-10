-- Clube do Livro 2027: banco de votos.
-- Cole tudo no Supabase em SQL Editor > New query e clique em Run.

create table if not exists public.votes (
  user_id    uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  name       text not null check (char_length(name) between 1 and 60),
  ranking    text[] not null check (array_length(ranking, 1) = 6),
  updated_at timestamptz not null default now()
);

alter table public.votes enable row level security;

-- Cada pessoa vê o próprio voto. Os votos dos outros (o placar) só depois de votar.
create or replace function public.ja_votou() returns boolean
  language sql stable security definer set search_path = ''
  as $$ select exists (select 1 from public.votes where user_id = auth.uid()) $$;
grant execute on function public.ja_votou() to authenticated;
create policy "ver votos" on public.votes
  for select to authenticated using (user_id = auth.uid() or public.ja_votou());

-- Cada pessoa só cria e muda o próprio voto.
create policy "criar meu voto" on public.votes
  for insert to authenticated with check (user_id = auth.uid());
create policy "mudar meu voto" on public.votes
  for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Permissão para quem entrou com email ler e gravar (projetos novos do Supabase não dão isso sozinhos).
grant select, insert, update on public.votes to authenticated;

-- Placar ao vivo.
alter publication supabase_realtime add table public.votes;

-- OPCIONAL: só deixar votar quem está numa lista de emails.
-- Tire os "--" das 4 linhas abaixo e troque os emails (minúsculas).
-- drop policy "criar meu voto" on public.votes;
-- create policy "criar meu voto" on public.votes
--   for insert to authenticated
--   with check (user_id = auth.uid() and lower(auth.jwt() ->> 'email') = any (array['pessoa1@exemplo.com', 'pessoa2@exemplo.com']));
