class UserPolicy < ApplicationPolicy
  # Only admins manage users (change their role and team).
  def index?  = user.admin?
  def update? = user.admin?

  # Which attributes the form may change. An admin cannot change their own role,
  # otherwise they could remove the last admin access by accident.
  def permitted_attributes
    record == user ? [ :team_id ] : [ :role, :team_id ]
  end
end
