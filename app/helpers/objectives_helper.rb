module ObjectivesHelper
  # [["Rascunho", "draft"], ["Ativo", "active"], ["Concluído", "done"]] for the status <select>.
  def objective_status_options
    Objective.statuses.keys.map { |status| [ Objective.human_attribute_name("status.#{status}"), status ] }
  end

  # "01/01/2027 a 31/03/2027", using the pt-BR date format.
  def objective_period(objective)
    "#{l(objective.starts_on)} a #{l(objective.ends_on)}"
  end
end
