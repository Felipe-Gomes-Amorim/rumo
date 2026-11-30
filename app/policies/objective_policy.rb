class ObjectivePolicy < ApplicationPolicy
  # Anyone logged in can open the list; the Scope below decides what is in it.
  def index?
    true
  end

  def show?
    same_team?
  end

  # Any role can create, as long as they belong to a team (the objective goes to that team).
  def create?
    user.team.present?
  end

  # Admins and managers edit any objective of their team; members only their own.
  def update?
    same_team? && (leader? || owner?)
  end

  def destroy?
    same_team? && leader?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      user.team ? scope.where(team: user.team) : scope.none
    end
  end

  private
    # Checked here too, not only in the Scope, so the policy is correct on its own.
    def same_team?
      user.team_id.present? && record.team_id == user.team_id
    end

    def leader?
      user.admin? || user.manager?
    end

    def owner?
      record.owner_id == user.id
    end
end
