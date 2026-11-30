require "rails_helper"

RSpec.describe "Passwords", type: :request do
  let(:user) { create(:user) }

  describe "POST /passwords" do
    it "emails reset instructions to an existing user" do
      expect { post passwords_path, params: { email_address: user.email_address } }
        .to have_enqueued_mail(PasswordsMailer, :reset)

      expect(response).to redirect_to(new_session_path)
    end

    it "gives the same answer for an unknown email, without sending anything" do
      expect { post passwords_path, params: { email_address: "nobody@example.com" } }
        .not_to have_enqueued_mail(PasswordsMailer, :reset)

      expect(response).to redirect_to(new_session_path)
    end
  end

  describe "PUT /passwords/:token" do
    it "changes the password with a valid token" do
      put password_path(user.password_reset_token),
          params: { password: "new-password", password_confirmation: "new-password" }

      expect(response).to redirect_to(new_session_path)
      expect(user.reload.authenticate("new-password")).to be_truthy
    end

    it "rejects an invalid token" do
      put password_path("invalid-token"),
          params: { password: "new-password", password_confirmation: "new-password" }

      expect(response).to redirect_to(new_password_path)
    end
  end
end
