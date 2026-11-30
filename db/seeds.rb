# Demo data for development: one team with an admin, a manager and two members.
# Every user logs in with the same password (see README). Safe to run more than once.

# These accounts have a known password, so they must never exist in production.
raise "db/seeds.rb holds demo accounts and must not run in production" if Rails.env.production?

password = "password123"

team = Team.find_or_create_by!(name: "Produto")

[
  { name: "Alice Admin",     email_address: "admin@example.com",   role: :admin },
  { name: "Gabriel Gestor",  email_address: "gestor@example.com",  role: :manager },
  { name: "Marina Membro",   email_address: "marina@example.com",  role: :member },
  { name: "Mateus Membro",   email_address: "mateus@example.com",  role: :member }
].each do |attributes|
  # The block runs only when the user doesn't exist yet, which keeps the seeds idempotent.
  User.find_or_create_by!(email_address: attributes[:email_address]) do |user|
    user.name = attributes[:name]
    user.role = attributes[:role]
    user.team = team
    user.password = password
  end
end

# Example objectives: one from the manager (active) and one from a member (draft).
quarter_start = Date.current.beginning_of_quarter
quarter_end = Date.current.end_of_quarter

[
  { title: "Lançar a primeira versão do app", owner: "gestor@example.com", status: :active,
    description: "Colocar o app no ar para o time usar no dia a dia." },
  { title: "Melhorar a cobertura de testes", owner: "marina@example.com", status: :draft,
    description: "Cobrir os fluxos principais com specs." }
].each do |attributes|
  team.objectives.find_or_create_by!(title: attributes[:title]) do |objective|
    objective.owner = User.find_by!(email_address: attributes[:owner])
    objective.status = attributes[:status]
    objective.description = attributes[:description]
    objective.starts_on = quarter_start
    objective.ends_on = quarter_end
  end
end

# Key results for the active objective, moved by check-ins from the manager (the same
# path the app uses: each check-in updates the key result's current value).
launch = team.objectives.find_by!(title: "Lançar a primeira versão do app")
manager = User.find_by!(email_address: "gestor@example.com")

[
  { title: "Usuários ativos por semana", start_value: 0, target_value: 50, unit: "usuários",
    check_ins: [ [ 14, 8, "Primeiros usuários do time interno" ], [ 7, 20, "Abrimos para mais dois times" ] ] },
  { title: "Tempo médio de carregamento", start_value: 4, target_value: 1, unit: "segundos",
    check_ins: [ [ 14, 3.2, "Cache nas consultas principais" ], [ 7, 2.5, "Imagens otimizadas" ] ] }
].each do |attributes|
  key_result = launch.key_results.find_or_create_by!(title: attributes[:title]) do |new_key_result|
    new_key_result.assign_attributes(attributes.slice(:start_value, :target_value, :unit))
  end

  # Only on the first run, so running the seeds again adds no duplicate check-ins.
  next if key_result.check_ins.exists?

  attributes[:check_ins].each do |days_ago, value, comment|
    key_result.check_ins.create!(user: manager, value: value, comment: comment, checked_on: Date.current - days_ago)
  end
end

puts "Seeds: #{Team.count} time(s), #{User.count} usuário(s), #{Objective.count} objetivo(s), " \
     "#{KeyResult.count} resultado(s)-chave, #{CheckIn.count} check-in(s)." unless Rails.env.test?
