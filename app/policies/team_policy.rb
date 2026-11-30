class TeamPolicy < ApplicationPolicy
  # Only admins manage teams. new? and edit? already delegate to create? and update?.
  def index?   = user.admin?
  def show?    = user.admin?
  def create?  = user.admin?
  def update?  = user.admin?
  def destroy? = user.admin?
end
