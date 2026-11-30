module Admin
  class UsersController < BaseController
    before_action :set_user, only: %i[ edit update ]

    def index
      authorize User
      @users = User.includes(:team).order(:name)
    end

    def edit
    end

    def update
      # permitted_attributes asks UserPolicy which fields this admin may change for this user.
      if @user.update(permitted_attributes(@user))
        redirect_to admin_users_path, notice: "Usuário atualizado."
      else
        render :edit, status: :unprocessable_content
      end
    end

    private
      def set_user
        @user = User.find(params[:id])
        authorize @user
      end
  end
end
