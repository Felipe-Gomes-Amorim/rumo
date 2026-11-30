require "rails_helper"

RSpec.describe CheckInPolicy, type: :policy do
  subject(:policy) { described_class }

  let(:team) { create(:team) }
  let(:member) { create(:user, :member, team: team) }

  def check_in_on(objective)
    build(:check_in, key_result: create(:key_result, objective: objective))
  end

  let(:own_check_in) { check_in_on(create(:objective, team: team, owner: member)) }
  let(:teammate_check_in) { check_in_on(create(:objective, team: team)) }
  let(:other_team_check_in) { check_in_on(create(:objective)) }

  # Roadmap table: admin and manager check in on any key result of the team;
  # members only on key results of their own objectives.
  permissions :create?, :new? do
    context "for an admin" do
      let(:user) { create(:user, :admin, team: team) }

      it { expect(policy).to permit(user, teammate_check_in) }
      it { expect(policy).not_to permit(user, other_team_check_in) }
    end

    context "for a manager" do
      let(:user) { create(:user, :manager, team: team) }

      it { expect(policy).to permit(user, teammate_check_in) }
      it { expect(policy).not_to permit(user, other_team_check_in) }
    end

    context "for a member" do
      it "allows key results of their own objectives" do
        expect(policy).to permit(member, own_check_in)
      end

      it "denies key results of a teammate's objective" do
        expect(policy).not_to permit(member, teammate_check_in)
      end

      it "denies key results of another team" do
        expect(policy).not_to permit(member, other_team_check_in)
      end
    end
  end

  # Check-ins are history: nobody edits or deletes them.
  permissions :update?, :edit?, :destroy? do
    it "denies even an admin" do
      expect(policy).not_to permit(create(:user, :admin, team: team), teammate_check_in)
    end
  end
end
