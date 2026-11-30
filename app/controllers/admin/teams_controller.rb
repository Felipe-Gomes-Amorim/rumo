module Admin
  class TeamsController < BaseController
    before_action :set_team, only: %i[ edit update destroy ]

    def index
      authorize Team
      @teams = Team.includes(:users).order(:name)
    end

    def new
      @team = Team.new
      authorize @team
    end

    def create
      @team = Team.new(team_params)
      authorize @team

      if @team.save
        redirect_to admin_teams_path, notice: "Time criado."
      else
        render :new, status: :unprocessable_content
      end
    end

    def edit
    end

    def update
      if @team.update(team_params)
        redirect_to admin_teams_path, notice: "Time atualizado."
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      # destroy returns false when restrict_with_error blocks it (the team still has users).
      if @team.destroy
        redirect_to admin_teams_path, notice: "Time apagado.", status: :see_other
      else
        redirect_to admin_teams_path, alert: @team.errors.full_messages.to_sentence, status: :see_other
      end
    end

    private
      def set_team
        @team = Team.find(params[:id])
        authorize @team
      end

      def team_params
        params.expect(team: [ :name ])
      end
  end
end
