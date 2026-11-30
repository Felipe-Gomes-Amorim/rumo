class Objective < ApplicationRecord
  # class_name: the owner is a User (otherwise Rails would look for an Owner class).
  belongs_to :owner, class_name: "User", inverse_of: :owned_objectives
  belongs_to :team

  enum :status, { draft: "draft", active: "active", done: "done" }, validate: true

  validates :title, :starts_on, :ends_on, presence: true
  validate :ends_on_not_before_starts_on

  # Status name for display, e.g. "Ativo" (translations in config/locales/pt-BR.yml).
  def human_status
    self.class.human_attribute_name("status.#{status}")
  end

  private
    # Same rule as the objectives_period_order check constraint, but with a friendly message.
    def ends_on_not_before_starts_on
      return if starts_on.blank? || ends_on.blank?

      errors.add(:ends_on, :before_start) if ends_on < starts_on
    end
end
