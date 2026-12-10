-- Rode uma vez no SQL Editor do Supabase.
-- Faz o banco só mostrar o placar para quem já votou.
create or replace function public.ja_votou() returns boolean
  language sql stable security definer set search_path = ''
  as $$ select exists (select 1 from public.votes where user_id = auth.uid()) $$;
grant execute on function public.ja_votou() to authenticated;
drop policy if exists "ver votos" on public.votes;
create policy "ver votos" on public.votes
  for select to authenticated using (user_id = auth.uid() or public.ja_votou());
