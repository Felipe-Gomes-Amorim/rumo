require "rails_helper"

RSpec.describe "Admin::Teams", type: :request do
  let(:team) { create(:team, name: "Produto") }

  context "as a manager or member" do
    it "denies access to a manager" do
      sign_in(create(:user, :manager, team: team))

      get admin_teams_path

      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq("Você não tem permissão para fazer isso.")
    end

    it "denies creating a team to a member" do
      sign_in(create(:user, :member, team: team))

      expect { post admin_teams_path, params: { team: { name: "Novo" } } }.not_to change(Team, :count)
    end
  end

  context "as an admin" do
    before { sign_in(create(:user, :admin, team: team)) }

    it "lists the teams with their number of users" do
      create(:team, name: "Vendas")

      get admin_teams_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Produto", "Vendas")
    end

    it "creates a team" do
      expect { post admin_teams_path, params: { team: { name: "Vendas" } } }.to change(Team, :count).by(1)
      expect(response).to redirect_to(admin_teams_path)
    end

    it "re-renders the form when the name is taken" do
      team

      post admin_teams_path, params: { team: { name: "produto" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Nome já está em uso")
    end

    it "renames a team" do
      patch admin_team_path(team), params: { team: { name: "Produto e Design" } }

      expect(team.reload.name).to eq("Produto e Design")
    end

    it "deletes an empty team" do
      empty = create(:team)

      expect { delete admin_team_path(empty) }.to change(Team, :count).by(-1)
    end

    it "refuses to delete a team that still has users" do
      team

      expect { delete admin_team_path(team) }.not_to change(Team, :count)
      expect(response).to redirect_to(admin_teams_path)
      expect(flash[:alert]).to include("Não é possível excluir")
    end
  end
end
