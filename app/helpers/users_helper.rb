module UsersHelper
  # [["Administrador", "admin"], ["Gestor", "manager"], ["Membro", "member"]] for the role <select>.
  def user_role_options
    User.roles.keys.map { |role| [ User.human_attribute_name("role.#{role}"), role ] }
  end
end
