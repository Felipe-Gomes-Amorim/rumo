class CheckInsController < ApplicationController
  before_action :set_key_result
  after_action :verify_authorized

  def new
    # CheckIn.new instead of check_ins.build: build would add the unsaved record to the
    # history shown on this same page.
    @check_in = CheckIn.new(key_result: @key_result, checked_on: Date.current)
    authorize @check_in
  end

  def create
    @check_in = CheckIn.new(check_in_params)
    @check_in.key_result = @key_result
    @check_in.user = Current.user
    authorize @check_in

    if @check_in.save
      redirect_to @key_result.objective, notice: "Check-in registrado."
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    # Only key results of objectives in the user's policy scope (their team): others are a 404.
    def set_key_result
      @key_result = KeyResult.where(objective: policy_scope(Objective)).find(params[:key_result_id])
    end

    # The author always comes from the logged-in user, never from the form.
    def check_in_params
      params.expect(check_in: [ :value, :comment, :checked_on ])
    end
end
