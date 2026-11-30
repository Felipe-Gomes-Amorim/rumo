require "rails_helper"

RSpec.describe ObjectivePolicy, type: :policy do
  subject(:policy) { described_class }

  let(:team) { create(:team) }
  let(:other_team) { create(:team) }

  let(:own_objective) { create(:objective, team: team, owner: user) }
  let(:teammate_objective) { create(:objective, team: team, owner: create(:user, team: team)) }
  let(:other_team_objective) { create(:objective, team: other_team) }

  context "for an admin" do
    let(:user) { create(:user, :admin, team: team) }

    permissions :show?, :update?, :edit?, :destroy? do
      it "allows any objective of their team" do
        expect(policy).to permit(user, teammate_objective)
      end

      it "denies objectives of other teams" do
        expect(policy).not_to permit(user, other_team_objective)
      end
    end

    permissions :create?, :new? do
      it { expect(policy).to permit(user, Objective.new(team: team)) }
    end
  end

  context "for a manager" do
    let(:user) { create(:user, :manager, team: team) }

    permissions :show?, :update?, :edit?, :destroy? do
      it "allows any objective of their team" do
        expect(policy).to permit(user, teammate_objective)
      end

      it "denies objectives of other teams" do
        expect(policy).not_to permit(user, other_team_objective)
      end
    end

    permissions :create?, :new? do
      it { expect(policy).to permit(user, Objective.new(team: team)) }
    end
  end

  context "for a member" do
    let(:user) { create(:user, :member, team: team) }

    permissions :show? do
      it "allows any objective of their team" do
        expect(policy).to permit(user, teammate_objective)
      end

      it "denies objectives of other teams" do
        expect(policy).not_to permit(user, other_team_objective)
      end
    end

    permissions :update?, :edit? do
      it "allows their own objectives" do
        expect(policy).to permit(user, own_objective)
      end

      it "denies objectives owned by a teammate" do
        expect(policy).not_to permit(user, teammate_objective)
      end
    end

    permissions :destroy? do
      it "denies even their own objectives" do
        expect(policy).not_to permit(user, own_objective)
      end
    end

    permissions :create?, :new? do
      it { expect(policy).to permit(user, Objective.new(team: team)) }
    end
  end

  context "for a user without a team" do
    let(:user) { create(:user, :manager, team: nil) }

    permissions :create?, :new? do
      it { expect(policy).not_to permit(user, Objective.new) }
    end
  end

  describe "Scope" do
    it "returns only the objectives of the user's team" do
      user = create(:user, team: team)
      mine = create(:objective, team: team)
      create(:objective, team: other_team)

      expect(ObjectivePolicy::Scope.new(user, Objective).resolve).to contain_exactly(mine)
    end

    it "returns nothing for a user without a team" do
      create(:objective)

      expect(ObjectivePolicy::Scope.new(create(:user, team: nil), Objective).resolve).to be_empty
    end
  end
end
