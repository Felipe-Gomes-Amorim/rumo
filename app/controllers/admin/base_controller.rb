module Admin
  # Parent of every admin controller. Access itself is decided by each record's policy
  # (TeamPolicy, UserPolicy); this only makes sure no action forgets to ask.
  class BaseController < ApplicationController
    after_action :verify_authorized
  end
end
