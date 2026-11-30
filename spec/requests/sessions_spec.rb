require "rails_helper"

RSpec.describe "Sessions", type: :request do
  # let! (with bang) creates the user before each example, even the ones that never call `user`.
  let!(:user) { create(:user, email_address: "ana@example.com") }

  describe "GET /session/new" do
    it "renders the login form" do
      get new_session_path

      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /session" do
    it "logs in with valid credentials" do
      expect {
        post session_path, params: { email_address: user.email_address, password: "password123" }
      }.to change(Session, :count).by(1)

      expect(response).to redirect_to(root_url)
      expect(cookies[:session_id]).to be_present
    end

    it "accepts the email address in any case" do
      post session_path, params: { email_address: "ANA@example.com", password: "password123" }

      expect(response).to redirect_to(root_url)
    end

    it "rejects a wrong password" do
      expect {
        post session_path, params: { email_address: user.email_address, password: "wrong-password" }
      }.not_to change(Session, :count)

      expect(response).to redirect_to(new_session_path)
      expect(flash[:alert]).to eq("E-mail ou senha inválidos.")
    end
  end

  describe "DELETE /session" do
    it "logs out" do
      sign_in(user)

      expect { delete session_path }.to change(Session, :count).by(-1)
      expect(response).to redirect_to(root_path)
    end

    it "requires being logged in" do
      delete session_path

      expect(response).to redirect_to(new_session_path)
    end
  end
end
