require "rails_helper"

RSpec.describe Objective, type: :model do
  it "is valid with the factory defaults" do
    expect(build(:objective)).to be_valid
  end

  it "requires a title" do
    objective = build(:objective, title: "")

    expect(objective).not_to be_valid
    expect(objective.errors[:title]).to be_present
  end

  it "requires start and end dates" do
    objective = build(:objective, starts_on: nil, ends_on: nil)

    expect(objective).not_to be_valid
    expect(objective.errors[:starts_on]).to be_present
    expect(objective.errors[:ends_on]).to be_present
  end

  it "rejects an end date before the start date" do
    objective = build(:objective, starts_on: Date.new(2027, 3, 31), ends_on: Date.new(2027, 1, 1))

    expect(objective).not_to be_valid
    expect(objective.errors[:ends_on]).to include("deve ser igual ou posterior à data de início")
  end

  it "accepts a period that starts and ends on the same day" do
    expect(build(:objective, starts_on: Date.new(2027, 1, 1), ends_on: Date.new(2027, 1, 1))).to be_valid
  end

  it "requires an owner and a team" do
    objective = build(:objective, owner: nil, team: nil)

    expect(objective).not_to be_valid
    expect(objective.errors[:owner]).to be_present
    expect(objective.errors[:team]).to be_present
  end

  describe "status" do
    it "defaults to draft" do
      expect(Objective.new.status).to eq("draft")
    end

    it "accepts draft, active and done" do
      expect(Objective.statuses.keys).to eq(%w[draft active done])
    end

    it "is invalid with an unknown status instead of raising" do
      objective = build(:objective, status: "archived")

      expect(objective).not_to be_valid
      expect(objective.errors[:status]).to be_present
    end

    it "has a translated name for display" do
      expect(build(:objective, status: :active).human_status).to eq("Ativo")
    end
  end

  describe "associations" do
    it "is listed in its team's and owner's objectives" do
      objective = create(:objective)

      expect(objective.team.objectives).to include(objective)
      expect(objective.owner.owned_objectives).to include(objective)
    end

    it "keeps a team with objectives from being destroyed" do
      objective = create(:objective)
      objective.owner.update!(team: nil)

      expect(objective.team.destroy).to be(false)
    end

    it "keeps a user who owns objectives from being destroyed" do
      objective = create(:objective)

      expect(objective.owner.destroy).to be(false)
    end
  end
end
