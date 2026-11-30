class ObjectivesController < ApplicationController
  before_action :require_team, except: :index
  before_action :set_objective, only: %i[ show edit update destroy ]

  def index
    @objectives = current_team ? current_team.objectives.includes(:owner).order(:ends_on, :title) : Objective.none
  end

  def show
  end

  def new
    # Date.current respects the app time zone (Brasília); Date.today would use the server's.
    @objective = current_team.objectives.build(starts_on: Date.current, ends_on: Date.current.end_of_quarter)
  end

  def create
    @objective = current_team.objectives.build(objective_params)
    @objective.owner = Current.user

    if @objective.save
      redirect_to @objective, notice: "Objetivo criado."
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @objective.update(objective_params)
      redirect_to @objective, notice: "Objetivo atualizado."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @objective.destroy!
    redirect_to objectives_path, notice: "Objetivo apagado.", status: :see_other
  end

  private
    def current_team
      Current.user.team
    end

    def require_team
      return if current_team

      redirect_to objectives_path, alert: "Você precisa fazer parte de um time para usar os objetivos."
    end

    # Looking up through the team means an objective of another team is simply "not found" (404).
    def set_objective
      @objective = current_team.objectives.find(params[:id])
    end

    # owner and team are never taken from the form: they come from the logged-in user.
    def objective_params
      params.expect(objective: [ :title, :description, :starts_on, :ends_on, :status ])
    end
end
