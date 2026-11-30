require "rails_helper"

RSpec.describe "CheckIns", type: :request do
  let(:team) { create(:team) }
  let(:member) { create(:user, :member, name: "Marina Membro", team: team) }
  let(:objective) { create(:objective, team: team, owner: member) }
  let(:key_result) do
    create(:key_result, objective: objective, title: "Usuários ativos", start_value: 0, target_value: 50, unit: "usuários")
  end

  let(:valid_params) do
    { check_in: { value: "20", comment: "Primeira semana com o app no ar", checked_on: Date.current.to_s } }
  end

  before { sign_in(member) }

  describe "GET /key_results/:key_result_id/check_ins/new" do
    it "shows the form with the key result's history" do
      create(:check_in, key_result: key_result, user: member, value: 10, comment: "Começamos",
                        checked_on: Date.current - 7)

      get new_key_result_check_in_path(key_result)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Usuários ativos", "Começamos", "Marina Membro")
    end

    it "lists only saved check-ins in the history (the empty form is not one of them)" do
      create(:check_in, key_result: key_result, user: member)

      get new_key_result_check_in_path(key_result)

      expect(response.body.scan("por Marina Membro").size).to eq(1)
    end
  end

  describe "POST /key_results/:key_result_id/check_ins" do
    it "records the check-in and moves the key result's current value" do
      expect { post key_result_check_ins_path(key_result), params: valid_params }
        .to change(key_result.check_ins, :count).by(1)

      check_in = key_result.check_ins.first
      expect(check_in.user).to eq(member)
      expect(check_in.comment).to eq("Primeira semana com o app no ar")
      expect(key_result.reload.current_value).to eq(20)
      expect(response).to redirect_to(objective_path(objective))
      expect(flash[:notice]).to eq("Check-in registrado.")
    end

    it "ignores an author sent in the form" do
      post key_result_check_ins_path(key_result), params: valid_params.deep_merge(check_in: { user_id: create(:user).id })

      expect(key_result.check_ins.first.user).to eq(member)
    end

    it "re-renders the form with errors when the data is invalid" do
      params = valid_params.deep_merge(check_in: { value: "", checked_on: (Date.current + 1).to_s })

      expect { post key_result_check_ins_path(key_result), params: params }.not_to change(CheckIn, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Valor não pode ficar em branco", "Data não pode estar no futuro")
    end

    it "does not let a member check in on a teammate's objective" do
      teammate_key_result = create(:key_result, objective: create(:objective, team: team))

      expect { post key_result_check_ins_path(teammate_key_result), params: valid_params }
        .not_to change(CheckIn, :count)
      expect(flash[:alert]).to eq("Você não tem permissão para fazer isso.")
    end

    it "lets a manager check in on any key result of the team" do
      sign_in(create(:user, :manager, team: team))

      expect { post key_result_check_ins_path(key_result), params: valid_params }.to change(CheckIn, :count).by(1)
    end

    it "answers 404 for a key result of another team" do
      post key_result_check_ins_path(create(:key_result)), params: valid_params

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "on the objective page" do
    it "shows the latest check-in and a check-in link" do
      create(:check_in, key_result: key_result, user: member, value: 20, comment: "Primeira semana")

      get objective_path(objective)

      expect(response.body).to include("Último check-in", "Primeira semana", "Marina Membro")
      expect(response.body).to include(new_key_result_check_in_path(key_result))
    end

    it "escapes the comment (no XSS)" do
      create(:check_in, key_result: key_result, user: member, comment: "<script>alert(1)</script>")

      get objective_path(objective)

      expect(response.body).not_to include("<script>alert(1)</script>")
      expect(response.body).to include("&lt;script&gt;")
    end

    it "hides the check-in link from a member on a teammate's objective" do
      teammate_objective = create(:objective, team: team)
      teammate_key_result = create(:key_result, objective: teammate_objective)

      get objective_path(teammate_objective)

      expect(response.body).not_to include(new_key_result_check_in_path(teammate_key_result))
    end
  end
end
