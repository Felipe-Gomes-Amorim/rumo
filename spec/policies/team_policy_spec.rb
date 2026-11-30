require "rails_helper"

RSpec.describe TeamPolicy, type: :policy do
  subject(:policy) { described_class }

  let(:team) { create(:team) }

  permissions :index?, :show?, :create?, :new?, :update?, :edit?, :destroy? do
    it "allows an admin" do
      expect(policy).to permit(create(:user, :admin), team)
    end

    it "denies a manager" do
      expect(policy).not_to permit(create(:user, :manager, team: team), team)
    end

    it "denies a member" do
      expect(policy).not_to permit(create(:user, :member, team: team), team)
    end
  end
end
