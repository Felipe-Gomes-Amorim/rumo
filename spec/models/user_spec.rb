require "rails_helper"

RSpec.describe User, type: :model do
  it "is valid with the factory defaults" do
    expect(build(:user)).to be_valid
  end

  it "requires a name" do
    user = build(:user, name: "")

    expect(user).not_to be_valid
    expect(user.errors[:name]).to be_present
  end

  it "requires a well-formed email address" do
    user = build(:user, email_address: "not-an-email")

    expect(user).not_to be_valid
    expect(user.errors[:email_address]).to be_present
  end

  it "normalizes the email address" do
    user = build(:user, email_address: "  Ana@Example.COM ")

    expect(user.email_address).to eq("ana@example.com")
  end

  it "rejects an email address already taken, ignoring case" do
    create(:user, email_address: "ana@example.com")
    user = build(:user, email_address: "ANA@example.com")

    expect(user).not_to be_valid
    expect(user.errors[:email_address]).to be_present
  end

  it "requires a password of at least 8 characters" do
    user = build(:user, password: "short")

    expect(user).not_to be_valid
    expect(user.errors[:password]).to be_present
  end

  describe "role" do
    it "defaults to member" do
      expect(User.new.role).to eq("member")
    end

    it "accepts admin, manager and member" do
      expect(User.roles.keys).to eq(%w[admin manager member])
    end

    it "offers a predicate for each role" do
      expect(build(:user, :manager)).to be_manager
      expect(build(:user, :manager)).not_to be_admin
    end

    it "has a translated name for display" do
      expect(build(:user, :admin).human_role).to eq("Administrador")
      expect(build(:user, :manager).human_role).to eq("Gestor")
      expect(build(:user, :member).human_role).to eq("Membro")
    end

    it "is invalid with an unknown role instead of raising" do
      user = build(:user, role: "owner")

      expect(user).not_to be_valid
      expect(user.errors[:role]).to be_present
    end
  end

  describe "team" do
    it "is optional" do
      expect(build(:user, team: nil)).to be_valid
    end

    it "belongs to a team when assigned" do
      team = create(:team)

      expect(create(:user, team: team).team).to eq(team)
    end
  end
end
