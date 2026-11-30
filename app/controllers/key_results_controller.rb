class KeyResultsController < ApplicationController
  before_action :set_objective
  before_action :set_key_result, only: %i[ edit update destroy ]
  after_action :verify_authorized

  def new
    @key_result = @objective.key_results.build
    authorize @key_result
  end

  def create
    @key_result = @objective.key_results.build(key_result_params)
    authorize @key_result

    if @key_result.save
      redirect_to @objective, notice: "Resultado-chave criado."
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @key_result.update(key_result_params)
      redirect_to @objective, notice: "Resultado-chave atualizado."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @key_result.destroy!
    redirect_to @objective, notice: "Resultado-chave apagado.", status: :see_other
  end

  private
    # Through the policy scope: an objective of another team is "not found" (404).
    def set_objective
      @objective = policy_scope(Objective).find(params[:objective_id])
    end

    # Through the objective: a key result id from a different objective is also a 404.
    def set_key_result
      @key_result = @objective.key_results.find(params[:id])
      authorize @key_result
    end

    # current_value is left out on purpose: only check-ins (step 8) move it.
    def key_result_params
      params.expect(key_result: [ :title, :start_value, :target_value, :unit ])
    end
end
