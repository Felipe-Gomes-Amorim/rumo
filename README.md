# Rumo

App de metas e feedback para times no formato OKR (objetivos, resultados-chave e check-ins), feito com Ruby on Rails 8 e PostgreSQL.

> Projeto de estudo em andamento. O roteiro está em [ETAPA-1-Rails-Metas.md](ETAPA-1-Rails-Metas.md).

## Stack

- Ruby 3.4 (versão exata em `.ruby-version`)
- Rails 8.1
- PostgreSQL 17

## Como rodar

Pré-requisitos: Ruby, Bundler e um PostgreSQL rodando localmente.

```sh
bundle install
bin/rails db:prepare
bin/dev
```

Abra <http://localhost:3000>.

### Conexão com o banco

Em desenvolvimento e teste, o app conecta em `localhost` com o usuário `postgres`. Para usar outros valores, defina estas variáveis de ambiente:

| Variável            | Padrão      |
|---------------------|-------------|
| `DATABASE_HOST`     | `localhost` |
| `DATABASE_USERNAME` | `postgres`  |
| `DATABASE_PASSWORD` | (vazio)     |

### Contas de demonstração

Quando cria o banco pela primeira vez, o `bin/rails db:prepare` também roda os seeds (`db/seeds.rb`), que criam o time **Produto** com estas contas. Num banco que já existe, rode `bin/rails db:seed`. Todas usam a senha `password123`:

| Papel         | E-mail               |
|---------------|----------------------|
| Administrador | `admin@example.com`  |
| Gestor        | `gestor@example.com` |
| Membro        | `marina@example.com` |
| Membro        | `mateus@example.com` |

Os seeds podem rodar várias vezes sem duplicar dados (`bin/rails db:seed`) e se recusam a rodar em produção.

## Times e papéis

- Cada usuário tem um papel (`role`): `admin`, `manager` ou `member`. O papel fica gravado como texto no banco, e quem se cadastra começa como `member`.
- O time é opcional: quem acabou de se cadastrar fica sem time até um admin definir um.
- Não é possível apagar um time que ainda tem usuários.

## Objetivos

- Um objetivo tem título, descrição, período (início e fim), status (`draft`, `active`, `done`), responsável (`owner`) e time.
- O responsável e o time vêm do usuário logado, nunca do formulário.
- Cada usuário só vê e altera objetivos do próprio time. As buscas partem de `Current.user.team.objectives`, então um objetivo de outro time responde 404.
- Um período que termina antes de começar é rejeitado no model, com mensagem amigável, e no banco, por uma check constraint.

## Resultados-chave e progresso

- Cada objetivo tem resultados-chave (KRs) com título, valor inicial, valor alvo, valor atual e unidade. Os valores são `decimal`, guardados sem erros de arredondamento.
- Um KR novo começa com o valor atual igual ao inicial. O formulário não edita o valor atual: só os check-ins mudam esse valor.
- O progresso de um KR é `(atual − inicial) / (alvo − inicial)`, de 0% a 100% (`KeyResult#progress`). A fórmula funciona para metas que diminuem, como "tempo de carregamento de 4s para 1s".
- O alvo não pode ser igual ao inicial, porque a conta dividiria por zero. O model valida isso e o banco também garante, com uma check constraint.
- O progresso do objetivo é a média dos seus KRs (`Objective#progress`).
- Quem pode editar o objetivo pode criar, editar e remover os KRs dele (`KeyResultPolicy` reaproveita a `ObjectivePolicy`).

## Check-ins

- Um check-in registra um novo valor para um KR, com comentário, data e autor (o usuário logado).
- O check-in é gravado e o valor atual do KR é atualizado na mesma transação: um callback `after_create` roda dentro do `save`. Se a atualização do KR falhar, o check-in também é desfeito.
- O valor atual do KR é o do check-in mais recente pela **data**. Um check-in lançado com atraso, com data antiga, entra no histórico sem sobrescrever um valor mais novo. A data não pode estar no futuro.
- Check-ins não podem ser editados nem apagados, porque são o histórico. Para corrigir um valor, faça um novo check-in.
- Quem pode: admin e gestor em qualquer KR do time; membro só nos KRs dos próprios objetivos (`CheckInPolicy`).
- Rotas: `/key_results/:id/check_ins/new`, com um nível de aninhamento só, como recomenda o guia de rotas do Rails.

## Autorização

As regras de acesso ficam em policies do [Pundit](https://github.com/varvet/pundit), em `app/policies/`:

| Ação                                 | admin | manager | member                  |
|--------------------------------------|:-----:|:-------:|:-----------------------:|
| Ver objetivos do próprio time        | sim   | sim     | sim                     |
| Criar objetivo (precisa ter um time) | sim   | sim     | sim                     |
| Editar objetivo do time              | sim   | sim     | só os seus              |
| Apagar objetivo                      | sim   | sim     | não                     |
| Fazer check-in em KR                 | sim   | sim     | só nos seus objetivos   |
| Gerenciar times e usuários (`/admin`)| sim   | não     | não                     |

- A `ApplicationPolicy` nega tudo por padrão, e cada policy libera o que a tabela permite.
- O que cada papel vê vem do `ObjectivePolicy::Scope`: só objetivos do próprio time. Por isso um objetivo de outro time responde 404.
- Uma ação negada redireciona com a mensagem "Você não tem permissão para fazer isso.".
- `verify_authorized` e `verify_policy_scoped` fazem o teste falhar se alguma action esquecer de checar permissão.
- Um admin não consegue mudar o próprio papel, para não perder o acesso sem querer.

## Autenticação

Usa o gerador nativo do Rails 8 (`bin/rails generate authentication`), sem Devise:

- Senhas guardadas com bcrypt (`has_secure_password`), mínimo de 8 caracteres
- Login cria um registro em `sessions` e um cookie assinado com o id dele; logout apaga os dois
- Todas as páginas exigem login por padrão; as públicas usam `allow_unauthenticated_access`
- Cadastro (`RegistrationsController`) e recuperação de senha por e-mail
- Limite de 10 tentativas a cada 3 minutos no login, no cadastro e na recuperação de senha

Em desenvolvimento, o e-mail de recuperação de senha ainda não é entregue (não há servidor SMTP configurado).

## Como testar

Os testes usam [RSpec](https://rspec.info/) e [FactoryBot](https://github.com/thoughtbot/factory_bot_rails):

```sh
bin/rails db:test:prepare
bundle exec rspec
```

O CI (GitHub Actions) roda a mesma suíte contra um PostgreSQL 17, além de RuboCop, Brakeman e auditorias de dependências.

## Status

- [x] Passo 1: esqueleto e página inicial
- [x] Passo 2: CI com RSpec
- [x] Passo 3: login, cadastro e logout
- [x] Passo 4: times e papéis
- [x] Passo 5: objetivos (CRUD)
- [x] Passo 6: autorização com Pundit e área de admin
- [x] Passo 7: resultados-chave e cálculo de progresso
- [x] Passo 8: check-ins
- [ ] Passo 9: README final
