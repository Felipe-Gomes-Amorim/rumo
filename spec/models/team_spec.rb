require "rails_helper"

RSpec.describe Team, type: :model do
  it "is valid with the factory defaults" do
    expect(build(:team)).to be_valid
  end

  it "requires a name" do
    team = build(:team, name: "")

    expect(team).not_to be_valid
    expect(team.errors[:name]).to be_present
  end

  it "requires a unique name, ignoring case" do
    create(:team, name: "Produto")
    team = build(:team, name: "PRODUTO")

    expect(team).not_to be_valid
    expect(team.errors[:name]).to be_present
  end

  it "has many users" do
    team = create(:team)
    ana = create(:user, team: team)
    bia = create(:user, team: team)

    expect(team.users).to contain_exactly(ana, bia)
  end

  it "cannot be destroyed while it has users" do
    team = create(:team)
    create(:user, team: team)

    expect(team.destroy).to be(false)
    expect(team.errors[:base]).to be_present
    expect(Team.exists?(team.id)).to be(true)
  end

  it "can be destroyed when it has no users" do
    team = create(:team)

    expect { team.destroy }.to change(Team, :count).by(-1)
  end
end
