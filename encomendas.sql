-- Rode uma vez no SQL Editor do Supabase.
-- Guarda, para cada pessoa e cada livro, quem vai trazer do Brasil: Gabi, Maria ou ninguém (já tem / Kindle).
create table if not exists public.encomendas (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  book_id    text not null,
  quem       text not null check (quem in ('gabi', 'maria', 'nao')),
  name       text not null check (char_length(name) between 1 and 60),
  updated_at timestamptz not null default now(),
  primary key (user_id, book_id)
);

alter table public.encomendas enable row level security;

-- Todo mundo que entrou vê os pedidos (para a Gabi e a Maria saberem o que comprar).
create policy "ver encomendas" on public.encomendas
  for select to authenticated using (true);
-- Cada pessoa só cria, muda e apaga os próprios pedidos.
create policy "criar minha encomenda" on public.encomendas
  for insert to authenticated with check (user_id = auth.uid());
create policy "mudar minha encomenda" on public.encomendas
  for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "apagar minha encomenda" on public.encomendas
  for delete to authenticated using (user_id = auth.uid());

grant select, insert, update, delete on public.encomendas to authenticated;
alter publication supabase_realtime add table public.encomendas;
