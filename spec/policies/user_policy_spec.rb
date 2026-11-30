require "rails_helper"

RSpec.describe UserPolicy, type: :policy do
  subject(:policy) { described_class }

  let(:someone) { create(:user) }

  permissions :index?, :update?, :edit? do
    it "allows an admin" do
      expect(policy).to permit(create(:user, :admin), someone)
    end

    it "denies a manager" do
      expect(policy).not_to permit(create(:user, :manager), someone)
    end

    it "denies a member" do
      expect(policy).not_to permit(create(:user, :member), someone)
    end
  end

  describe "#permitted_attributes" do
    let(:admin) { create(:user, :admin) }

    it "lets an admin change another user's role and team" do
      expect(described_class.new(admin, someone).permitted_attributes).to contain_exactly(:role, :team_id)
    end

    it "does not let an admin change their own role, so they cannot lock themselves out" do
      expect(described_class.new(admin, admin).permitted_attributes).to contain_exactly(:team_id)
    end
  end
end
