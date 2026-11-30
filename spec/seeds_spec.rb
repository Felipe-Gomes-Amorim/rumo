require "rails_helper"

RSpec.describe "db/seeds.rb" do
  def load_seeds
    Rails.application.load_seed
  end

  it "creates one team with an admin, a manager and two members" do
    load_seeds

    team = Team.find_by!(name: "Produto")
    expect(team.users.admin.count).to eq(1)
    expect(team.users.manager.count).to eq(1)
    expect(team.users.member.count).to eq(2)
  end

  it "creates example objectives for the team" do
    load_seeds

    team = Team.find_by!(name: "Produto")
    expect(team.objectives.count).to eq(2)
    expect(team.objectives.map(&:owner).map(&:role)).to contain_exactly("manager", "member")
  end

  it "gives the active objective key results with some progress" do
    load_seeds

    objective = Objective.find_by!(title: "Lançar a primeira versão do app")
    expect(objective.key_results.count).to eq(2)
    expect(objective.progress).to be_between(1, 99)
  end

  it "moves key results through check-ins, not by setting values directly" do
    load_seeds

    KeyResult.find_each do |key_result|
      expect(key_result.check_ins).to be_present
      expect(key_result.current_value).to eq(key_result.check_ins.first.value)
    end
  end

  it "creates users that can log in with the documented password" do
    load_seeds

    expect(User.authenticate_by(email_address: "admin@example.com", password: "password123")).to be_present
  end

  it "can run twice without duplicating anything" do
    load_seeds

    expect { load_seeds }.not_to change { [ Team.count, User.count, Objective.count, KeyResult.count, CheckIn.count ] }
  end

  it "refuses to run in production" do
    allow(Rails.env).to receive(:production?).and_return(true)

    expect { load_seeds }.to raise_error(/production/)
    expect(User.count).to eq(0)
  end
end
