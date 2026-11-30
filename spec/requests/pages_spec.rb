require "rails_helper"

RSpec.describe "Pages", type: :request do
  describe "GET /" do
    it "renders the home page" do
      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("<h1>Rumo</h1>")
    end

    it "offers login and sign-up links to visitors" do
      get root_path

      expect(response.body).to include("Entrar", "Criar conta")
    end

    it "greets a logged-in user and offers logout" do
      sign_in(create(:user, name: "Ana Souza"))

      get root_path

      expect(response.body).to include("Olá, Ana Souza", "Sair")
    end

    it "shows the user's role and team" do
      sign_in(create(:user, :manager, team: create(:team, name: "Produto")))

      get root_path

      expect(response.body).to include("Gestor · Produto")
    end

    it "says when the user has no team yet" do
      sign_in(create(:user))

      get root_path

      expect(response.body).to include("Membro · sem time")
    end
  end
end
