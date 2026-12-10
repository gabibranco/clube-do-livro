# Como pôr a votação no ar

A página fica no GitHub Pages e os votos ficam no Supabase. Os dois são grátis.

## 1. Criar o banco no Supabase

1. Crie uma conta em https://supabase.com e um projeto novo (região: São Paulo).
2. Abra **SQL Editor > New query**.
3. Cole todo o arquivo `supabase.sql` e clique em **Run**.

## 2. Copiar as chaves para a página

1. No Supabase, abra **Project Settings > API**.
2. Copie a **Project URL** e a chave **anon public**.
3. Em `index.html`, troque `COLE_AQUI_A_URL` e `COLE_AQUI_A_CHAVE_ANON` por esses valores.

A chave anon é feita para ficar no código. As regras do banco garantem que cada pessoa só muda o próprio voto.

## 3. Publicar no GitHub Pages

1. Crie um repositório público chamado `clube-do-livro` e envie esta pasta.
2. No repositório, abra **Settings > Pages**.
3. Em **Branch**, escolha `main` e `/ (root)`, e salve.
4. O endereço fica `https://SEU-USUARIO.github.io/clube-do-livro/`.

## 4. Dizer ao Supabase qual é o endereço

1. No Supabase, abra **Authentication > URL Configuration**.
2. Em **Site URL**, cole o endereço do GitHub Pages.
3. Em **Redirect URLs**, adicione o mesmo endereço.

Sem isso, o link do email leva para o lugar errado.

## 5. Testar

1. Abra o endereço no celular.
2. Escreva seu email e toque em **Receber link de acesso**.
3. Toque no link do email, monte a estante e salve o voto.
4. O placar no fim da página deve mostrar 1 voto.

## Limite de emails

O email que vem com o Supabase manda poucos emails por hora. Cada pessoa só precisa de um link, porque o celular continua logado depois. Se muita gente pedir o link ao mesmo tempo, alguém pode ver "Muitos pedidos de link". A pessoa espera e tenta de novo.

Para tirar o limite, ligue um serviço de email próprio em **Authentication > Emails > SMTP Settings**. O Resend (https://resend.com) é grátis até 100 emails por dia.

## Só deixar votar quem é do clube

Do jeito que está, qualquer pessoa com o link consegue entrar e votar. Para limitar a uma lista de emails, use o bloco **OPCIONAL** no fim de `supabase.sql`.

## Arquivos

- `index.html`: a página da votação.
- `supabase.sql`: a criação do banco de votos.
- `claude-artifact.html`: a versão antiga, que salva os votos no claude.ai. Não vai para o GitHub.
