class CheckInPolicy < ApplicationPolicy
  # The roadmap rule for check-ins (admin and manager: any key result of the team;
  # member: only their own objectives) is the same as editing the objective.
  def create?
    ObjectivePolicy.new(user, record.key_result.objective).update?
  end

  # update? and destroy? stay false (inherited): check-ins are history, never rewritten.
end
