require "rails_helper"

RSpec.describe "KeyResults", type: :request do
  let(:team) { create(:team) }
  let(:member) { create(:user, :member, team: team) }
  let(:objective) { create(:objective, team: team, owner: member) }

  let(:valid_params) do
    { key_result: { title: "Clientes ativos", start_value: "100", target_value: "300", unit: "clientes" } }
  end

  before { sign_in(member) }

  describe "POST /objectives/:objective_id/key_results" do
    it "adds a key result to an objective the user may edit" do
      expect { post objective_key_results_path(objective), params: valid_params }
        .to change(objective.key_results, :count).by(1)

      key_result = objective.key_results.last
      expect(key_result.current_value).to eq(100)
      expect(response).to redirect_to(objective_path(objective))
    end

    it "ignores a current value sent in the form (check-ins move it)" do
      post objective_key_results_path(objective), params: valid_params.deep_merge(key_result: { current_value: "999" })

      expect(objective.key_results.last.current_value).to eq(100)
    end

    it "re-renders the form with errors when the data is invalid" do
      params = valid_params.deep_merge(key_result: { title: "", target_value: "100" })

      expect { post objective_key_results_path(objective), params: params }.not_to change(KeyResult, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Valor alvo deve ser diferente do valor inicial")
    end

    it "does not let a member add key results to a teammate's objective" do
      teammate_objective = create(:objective, team: team)

      expect { post objective_key_results_path(teammate_objective), params: valid_params }
        .not_to change(KeyResult, :count)
      expect(flash[:alert]).to eq("Você não tem permissão para fazer isso.")
    end

    it "answers 404 for an objective of another team" do
      post objective_key_results_path(create(:objective)), params: valid_params

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /objectives/:objective_id/key_results/:id" do
    it "updates the key result" do
      key_result = create(:key_result, objective: objective)

      patch objective_key_result_path(objective, key_result), params: { key_result: { title: "Novo título" } }

      expect(key_result.reload.title).to eq("Novo título")
      expect(response).to redirect_to(objective_path(objective))
    end

    it "answers 404 when the key result belongs to another objective" do
      foreign_key_result = create(:key_result, objective: create(:objective, team: team, owner: member))

      patch objective_key_result_path(objective, foreign_key_result), params: { key_result: { title: "X" } }

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /objectives/:objective_id/key_results/:id" do
    it "removes the key result" do
      key_result = create(:key_result, objective: objective)

      expect { delete objective_key_result_path(objective, key_result) }.to change(KeyResult, :count).by(-1)
      expect(response).to redirect_to(objective_path(objective))
    end
  end

  describe "on the objective page" do
    it "lists key results with their progress and the objective's average" do
      create(:key_result, objective: objective, title: "Clientes ativos",
                          start_value: 100, target_value: 300, current_value: 200, unit: "clientes")
      create(:key_result, objective: objective, title: "NPS", start_value: 0, target_value: 50, current_value: 0)

      get objective_path(objective)

      expect(response.body).to include("Clientes ativos", "200 clientes (meta: 300 clientes)", "50%")
      expect(response.body).to include("Progresso do objetivo: 25%")
    end

    it "shows each objective's progress on the objectives list" do
      create(:key_result, objective: objective, start_value: 0, target_value: 10, current_value: 4)

      get objectives_path

      expect(response.body).to include("40%")
    end

    it "hides key result actions from a member on a teammate's objective" do
      create(:key_result, objective: create(:objective, team: team, title: "Do colega"))

      get objective_path(Objective.find_by!(title: "Do colega"))

      expect(response.body).not_to include("Novo resultado-chave")
    end
  end
end
