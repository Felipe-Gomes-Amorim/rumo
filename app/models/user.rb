class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  # Optional: a user who just signed up has no team until an admin assigns one.
  belongs_to :team, optional: true
  # foreign_key: objectives point to their owner through owner_id, not user_id.
  has_many :owned_objectives, class_name: "Objective", foreign_key: :owner_id,
                              inverse_of: :owner, dependent: :restrict_with_error
  # Check-ins are history: a user who made some cannot simply be deleted.
  has_many :check_ins, dependent: :restrict_with_error

  # Stored as strings ("admin"...) so the database is readable and reordering is safe.
  # validate: true turns an unknown role into a validation error instead of an ArgumentError.
  enum :role, { admin: "admin", manager: "manager", member: "member" }, validate: true

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :name, presence: true
  validates :email_address, presence: true, uniqueness: true,
                            format: { with: URI::MailTo::EMAIL_REGEXP }
  # allow_nil: updating other fields doesn't require re-entering the password.
  validates :password, length: { minimum: 8 }, allow_nil: true

  # Role name for display, e.g. "Gestor" (translations in config/locales/pt-BR.yml).
  def human_role
    self.class.human_attribute_name("role.#{role}")
  end
end
