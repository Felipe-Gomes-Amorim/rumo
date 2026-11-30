class ApplicationController < ActionController::Base
  include Authentication
  include Pundit::Authorization

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private
    # Pundit calls current_user by default; our logged-in user lives in Current.user.
    def pundit_user
      Current.user
    end

    def user_not_authorized
      redirect_back_or_to root_path, alert: "Você não tem permissão para fazer isso."
    end
end
