require "rails_helper"

RSpec.describe "Objectives", type: :request do
  let(:team) { create(:team, name: "Produto") }
  let(:user) { create(:user, name: "Ana Souza", team: team) }
  let(:other_team_objective) { create(:objective, title: "Segredo de outro time") }

  let(:valid_params) do
    { objective: { title: "Lançar o app", description: "Primeira versão",
                   starts_on: "2027-01-01", ends_on: "2027-03-31", status: "active" } }
  end

  it "requires being logged in" do
    get objectives_path

    expect(response).to redirect_to(new_session_path)
  end

  context "when logged in" do
    before { sign_in(user) }

    describe "GET /objectives" do
      it "lists only the objectives of the user's team" do
        create(:objective, title: "Objetivo do meu time", team: team)
        other_team_objective

        get objectives_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Objetivo do meu time")
        expect(response.body).not_to include("Segredo de outro time")
      end
    end

    describe "GET /objectives/:id" do
      it "shows an objective of the user's team" do
        objective = create(:objective, title: "Lançar o app", team: team)

        get objective_path(objective)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Lançar o app")
        expect(response.body).to include("01/01/2027 a 31/03/2027")
      end

      it "escapes user-provided text (no XSS)" do
        objective = create(:objective, title: "<script>alert(1)</script>",
                                       description: "<img src=x onerror=alert(1)>", team: team)

        get objective_path(objective)

        expect(response.body).not_to include("<script>alert(1)</script>")
        expect(response.body).not_to include("<img src=x")
        expect(response.body).to include("&lt;script&gt;alert(1)&lt;/script&gt;")
      end

      it "answers 404 for an objective of another team" do
        get objective_path(other_team_objective)

        expect(response).to have_http_status(:not_found)
      end
    end

    describe "GET /objectives/new" do
      it "renders the form" do
        get new_objective_path

        expect(response).to have_http_status(:ok)
      end
    end

    describe "POST /objectives" do
      it "creates an objective owned by the user, in the user's team" do
        expect { post objectives_path, params: valid_params }.to change(Objective, :count).by(1)

        objective = Objective.last
        expect(objective.owner).to eq(user)
        expect(objective.team).to eq(team)
        expect(objective).to be_active
        expect(response).to redirect_to(objective_path(objective))
      end

      it "ignores owner and team sent in the form" do
        intruder_team = create(:team)
        params = valid_params.deep_merge(objective: { team_id: intruder_team.id, owner_id: create(:user).id })

        post objectives_path, params: params

        expect(Objective.last.team).to eq(team)
        expect(Objective.last.owner).to eq(user)
      end

      it "re-renders the form with errors when the data is invalid" do
        params = valid_params.deep_merge(objective: { title: "", ends_on: "2026-12-31" })

        expect { post objectives_path, params: params }.not_to change(Objective, :count)
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("Título não pode ficar em branco")
        expect(response.body).to include("Fim deve ser igual ou posterior à data de início")
      end
    end


    describe "PATCH /objectives/:id" do
      it "lets a member update their own objective" do
        objective = create(:objective, team: team, owner: user)

        patch objective_path(objective), params: { objective: { title: "Novo título", status: "done" } }

        expect(objective.reload.title).to eq("Novo título")
        expect(objective).to be_done
        expect(response).to redirect_to(objective_path(objective))
      end

      it "does not let a member update a teammate's objective" do
        objective = create(:objective, title: "Do colega", team: team)

        patch objective_path(objective), params: { objective: { title: "Alterado" } }

        expect(objective.reload.title).to eq("Do colega")
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq("Você não tem permissão para fazer isso.")
      end

      it "lets a manager update any objective of the team" do
        manager = create(:user, :manager, team: team)
        objective = create(:objective, team: team)
        sign_in(manager)

        patch objective_path(objective), params: { objective: { title: "Ajustado pelo gestor" } }

        expect(objective.reload.title).to eq("Ajustado pelo gestor")
      end

      it "answers 404 for an objective of another team" do
        patch objective_path(other_team_objective), params: { objective: { title: "Invadido" } }

        expect(response).to have_http_status(:not_found)
        expect(other_team_objective.reload.title).to eq("Segredo de outro time")
      end
    end

    describe "DELETE /objectives/:id" do
      it "does not let a member delete, not even their own objective" do
        objective = create(:objective, team: team, owner: user)

        expect { delete objective_path(objective) }.not_to change(Objective, :count)
        expect(flash[:alert]).to eq("Você não tem permissão para fazer isso.")
      end

      it "lets a manager delete an objective of the team" do
        sign_in(create(:user, :manager, team: team))
        objective = create(:objective, team: team)

        expect { delete objective_path(objective) }.to change(Objective, :count).by(-1)
        expect(response).to redirect_to(objectives_path)
      end

      it "answers 404 for an objective of another team" do
        sign_in(create(:user, :admin, team: team))
        other_team_objective

        expect { delete objective_path(other_team_objective) }.not_to change(Objective, :count)
        expect(response).to have_http_status(:not_found)
      end
    end

    describe "action links" do
      it "shows edit but not delete to a member on their own objective" do
        objective = create(:objective, team: team, owner: user)

        get objective_path(objective)

        expect(response.body).to include("Editar")
        expect(response.body).not_to include("Apagar")
      end

      it "shows neither edit nor delete to a member on a teammate's objective" do
        get objective_path(create(:objective, team: team))

        expect(response.body).not_to include("Editar")
        expect(response.body).not_to include("Apagar")
      end

      it "shows both to a manager" do
        sign_in(create(:user, :manager, team: team))

        get objective_path(create(:objective, team: team))

        expect(response.body).to include("Editar", "Apagar")
      end
    end
  end

  context "when the user has no team yet" do
    before { sign_in(create(:user, team: nil)) }

    it "explains it on the list" do
      get objectives_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Você ainda não faz parte de um time")
      expect(response.body).not_to include("Novo objetivo")
    end

    it "does not allow creating objectives" do
      expect { post objectives_path, params: valid_params }.not_to change(Objective, :count)
      expect(flash[:alert]).to eq("Você não tem permissão para fazer isso.")
    end
  end
end
