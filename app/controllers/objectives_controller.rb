class ObjectivesController < ApplicationController
  before_action :set_objective, only: %i[ show edit update destroy ]

  # Safety net: raises in development and tests if an action forgets to call
  # authorize (or policy_scope on index), so a missing check is never silent.
  after_action :verify_authorized, except: :index
  after_action :verify_policy_scoped, only: :index

  def index
    @objectives = policy_scope(Objective).includes(:owner, :key_results).order(:ends_on, :title)
  end

  def show
  end

  def new
    # Date.current respects the app time zone (Brasília); Date.today would use the server's.
    @objective = build_objective(starts_on: Date.current, ends_on: Date.current.end_of_quarter)
    authorize @objective
  end

  def create
    @objective = build_objective(objective_params)
    authorize @objective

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
    # Looking up through the policy scope (the user's team) means an objective of another
    # team is simply "not found" (404). authorize then applies the role rules (403 → redirect).
    def set_objective
      @objective = policy_scope(Objective).find(params[:id])
      authorize @objective
    end

    # owner and team are never taken from the form: they come from the logged-in user.
    def build_objective(attributes)
      Objective.new(attributes).tap do |objective|
        objective.team = Current.user.team
        objective.owner = Current.user
      end
    end

    def objective_params
      params.expect(objective: [ :title, :description, :starts_on, :ends_on, :status ])
    end
end
