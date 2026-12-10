-- Rode no SQL Editor do Supabase. Pode rodar mesmo se já rodou a versão anterior: ele ajusta o que existir.
-- Guarda quem precisa de cada livro em português (uma linha = essa pessoa precisa desse livro).
create table if not exists public.encomendas (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  book_id    text not null,
  quem       text not null default 'precisa',
  name       text not null check (char_length(name) between 1 and 60),
  updated_at timestamptz not null default now(),
  primary key (user_id, book_id)
);

-- Ajuste da versão anterior (Gabi/Maria): quem escolheu alguém para trazer passa a "precisa".
alter table public.encomendas drop constraint if exists encomendas_quem_check;
update public.encomendas set quem = 'precisa' where quem in ('gabi', 'maria');
delete from public.encomendas where quem <> 'precisa';
alter table public.encomendas alter column quem set default 'precisa';
alter table public.encomendas add constraint encomendas_quem_check check (quem = 'precisa');

alter table public.encomendas enable row level security;

drop policy if exists "ver encomendas" on public.encomendas;
drop policy if exists "criar minha encomenda" on public.encomendas;
drop policy if exists "mudar minha encomenda" on public.encomendas;
drop policy if exists "apagar minha encomenda" on public.encomendas;
-- Todo mundo que entrou vê quem precisa de quê.
create policy "ver encomendas" on public.encomendas
  for select to authenticated using (true);
-- Cada pessoa só marca e desmarca os próprios pedidos.
create policy "criar minha encomenda" on public.encomendas
  for insert to authenticated with check (user_id = auth.uid());
create policy "mudar minha encomenda" on public.encomendas
  for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "apagar minha encomenda" on public.encomendas
  for delete to authenticated using (user_id = auth.uid());

grant select, insert, update, delete on public.encomendas to authenticated;

do $$ begin
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and tablename = 'encomendas') then
    alter publication supabase_realtime add table public.encomendas;
  end if;
end $$;
