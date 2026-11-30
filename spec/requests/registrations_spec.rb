require "rails_helper"

RSpec.describe "Registrations", type: :request do
  describe "GET /registration/new" do
    it "renders the sign-up form" do
      get new_registration_path

      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /registration" do
    let(:valid_params) do
      { user: { name: "Ana Souza", email_address: "ana@example.com",
                password: "password123", password_confirmation: "password123" } }
    end

    it "creates the user and logs them in" do
      expect { post registration_path, params: valid_params }
        .to change(User, :count).by(1)
        .and change(Session, :count).by(1)

      expect(response).to redirect_to(root_url)
    end

    it "re-renders the form with errors when the data is invalid" do
      params = valid_params.deep_merge(user: { password_confirmation: "different" })

      expect { post registration_path, params: params }.not_to change(User, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Confirmação da senha não é igual a Senha")
    end

    it "ignores attributes that are not allowed" do
      params = valid_params.deep_merge(user: { id: 999 })

      post registration_path, params: params

      expect(User.last.id).not_to eq(999)
    end

    it "always creates a member without a team, even if the form says otherwise" do
      team = create(:team)
      params = valid_params.deep_merge(user: { role: "admin", team_id: team.id })

      post registration_path, params: params

      user = User.find_by!(email_address: "ana@example.com")
      expect(user).to be_member
      expect(user.team).to be_nil
    end
  end
end
