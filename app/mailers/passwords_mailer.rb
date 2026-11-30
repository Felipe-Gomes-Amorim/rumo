class PasswordsMailer < ApplicationMailer
  def reset(user)
    @user = user
    mail subject: "Redefina sua senha no Rumo", to: user.email_address
  end
end
