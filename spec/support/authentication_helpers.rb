module AuthenticationHelpers
  # Logs in through the real login endpoint, so specs exercise the same code users do.
  def sign_in(user, password: "password123")
    post session_path, params: { email_address: user.email_address, password: password }
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelpers, type: :request
end
