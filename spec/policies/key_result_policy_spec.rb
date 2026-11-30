require "rails_helper"

RSpec.describe KeyResultPolicy, type: :policy do
  subject(:policy) { described_class }

  let(:team) { create(:team) }
  let(:member) { create(:user, :member, team: team) }

  let(:own_key_result) { create(:key_result, objective: create(:objective, team: team, owner: member)) }
  let(:teammate_key_result) { create(:key_result, objective: create(:objective, team: team)) }
  let(:other_team_key_result) { create(:key_result) }

  # Managing a key result is editing its objective, so the rules follow ObjectivePolicy#update?.
  permissions :create?, :new?, :update?, :edit?, :destroy? do
    context "for an admin" do
      let(:user) { create(:user, :admin, team: team) }

      it { expect(policy).to permit(user, teammate_key_result) }
      it { expect(policy).not_to permit(user, other_team_key_result) }
    end

    context "for a manager" do
      let(:user) { create(:user, :manager, team: team) }

      it { expect(policy).to permit(user, teammate_key_result) }
      it { expect(policy).not_to permit(user, other_team_key_result) }
    end

    context "for a member" do
      it "allows key results of their own objectives" do
        expect(policy).to permit(member, own_key_result)
      end

      it "denies key results of a teammate's objective" do
        expect(policy).not_to permit(member, teammate_key_result)
      end

      it "denies key results of another team" do
        expect(policy).not_to permit(member, other_team_key_result)
      end
    end
  end
end
