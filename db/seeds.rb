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

puts "Seeds: #{Team.count} time(s), #{User.count} usuário(s)." unless Rails.env.test?
