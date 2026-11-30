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
- [ ] Passos 3 a 9: veja o roteiro
