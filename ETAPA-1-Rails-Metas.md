# Projeto: app de metas e feedback (OKR) — Etapa 1

Nome provisório: **Rumo** (troque se quiser).

## Objetivo da etapa 1
Ter um **esqueleto Rails rodando de ponta a ponta**: login, papéis, CRUD de metas, testes em RSpec e CI verde no GitHub. Sem IA, sem React, sem GraphQL ainda (isso vem nas etapas 2 a 5).

Conhecimentos exercitados: Ruby on Rails, PostgreSQL, modelagem de dados, autenticação e autorização, RSpec, Git com PRs, CI, documentação.

## Stack
- Ruby 3.3+ e Rails 8 (`rails new rumo --database=postgresql --skip-test`)
- PostgreSQL
- Autenticação: gerador nativo do Rails 8 (`bin/rails generate authentication`)
- Autorização: Pundit
- Testes: RSpec (`rspec-rails`), FactoryBot
- CI: GitHub Actions com serviço PostgreSQL
- Visual: ERB + CSS simples por enquanto (o React entra na etapa 2)

## Modelo de dados
- **User**: nome, e-mail, senha, `role` (enum: `admin`, `manager`, `member`), `team_id`
- **Team**: nome
- **Objective**: título, descrição, período (início/fim), `status` (enum: `draft`, `active`, `done`), `owner_id` (User), `team_id`
- **KeyResult**: `objective_id`, título, valor inicial, valor alvo, valor atual, unidade
- **CheckIn**: `key_result_id`, `user_id`, valor, comentário, data

## Regras de acesso (Pundit)
| Ação | admin | manager | member |
|---|---|---|---|
| Ver objetivos do próprio time | sim | sim | sim |
| Criar/editar objetivo do time | sim | sim | só os seus |
| Apagar objetivo | sim | sim | não |
| Fazer check-in em KR | sim | sim | só nos seus objetivos |
| Gerenciar usuários e times | sim | não | não |

## Roteiro (esqueleto primeiro, depois as camadas)
Faça um PR por passo. Cada PR termina com o CI verde.

1. **Esqueleto:** `rails new`, repositório no GitHub, README, página inicial. Rode o servidor.
2. **CI primeiro:** GitHub Actions com Ruby, PostgreSQL, `bundle exec rspec`. Um teste de exemplo passando.
3. **Login:** gerador de autenticação do Rails 8, cadastro de usuário, login e logout. Testes de request.
4. **Times e papéis:** modelos Team e User com `role`. Seeds com um admin, um gestor e dois membros.
5. **Objetivos (CRUD):** modelo, controller, views, validações. Specs de model e de request.
6. **Autorização:** Pundit e as regras da tabela acima. Um spec de policy para cada papel.
7. **Key Results:** CRUD aninhado no objetivo e cálculo do progresso (atual vs. alvo) em um método testado.
8. **Check-ins:** registrar valor e comentário, atualizando o valor atual do KR.
9. **README final:** como rodar, como testar, diagrama simples do modelo, decisões tomadas.

## Pronto quando
- `bundle exec rspec` passa localmente e no GitHub Actions
- Dá para logar como admin, gestor e membro e ver permissões diferentes
- Objetivo → KRs → check-ins funcionando com progresso calculado
- README explica rodar, testar e as decisões
