class KeyResultPolicy < ApplicationPolicy
  # A key result is part of its objective: whoever may edit the objective may manage its
  # key results. Reusing ObjectivePolicy keeps the rule in a single place.
  def create?  = objective_editable?
  def update?  = objective_editable?
  def destroy? = objective_editable?

  private
    def objective_editable?
      ObjectivePolicy.new(user, record.objective).update?
    end
end
