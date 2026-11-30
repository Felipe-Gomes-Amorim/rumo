require "rails_helper"

RSpec.describe "Admin::Users", type: :request do
  let(:team) { create(:team, name: "Produto") }
  let(:new_team) { create(:team, name: "Vendas") }
  let(:someone) { create(:user, name: "Bia Novata", team: nil) }

  it "denies access to a manager" do
    sign_in(create(:user, :manager, team: team))

    get admin_users_path

    expect(response).to redirect_to(root_path)
  end

  it "does not let a member promote themselves" do
    member = create(:user, :member, team: team)
    sign_in(member)

    patch admin_user_path(member), params: { user: { role: "admin" } }

    expect(member.reload).to be_member
  end

  context "as an admin" do
    let(:admin) { create(:user, :admin, team: team) }

    before { sign_in(admin) }

    it "lists users with their role and team" do
      someone

      get admin_users_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Bia Novata", "sem time")
    end

    it "assigns a role and a team to another user" do
      patch admin_user_path(someone), params: { user: { role: "manager", team_id: new_team.id } }

      someone.reload
      expect(someone).to be_manager
      expect(someone.team).to eq(new_team)
      expect(response).to redirect_to(admin_users_path)
    end

    it "rejects an unknown role" do
      patch admin_user_path(someone), params: { user: { role: "owner" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(someone.reload).to be_member
    end

    it "can change their own team but not their own role" do
      patch admin_user_path(admin), params: { user: { role: "member", team_id: new_team.id } }

      admin.reload
      expect(admin).to be_admin
      expect(admin.team).to eq(new_team)
    end
  end
end
