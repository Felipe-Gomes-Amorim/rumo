class Objective < ApplicationRecord
  # class_name: the owner is a User (otherwise Rails would look for an Owner class).
  belongs_to :owner, class_name: "User", inverse_of: :owned_objectives
  belongs_to :team
  # Key results only make sense inside their objective, so they go away with it.
  # Ordered here so the page and the progress average share one query.
  has_many :key_results, -> { order(:created_at, :id) }, dependent: :destroy

  enum :status, { draft: "draft", active: "active", done: "done" }, validate: true

  validates :title, :starts_on, :ends_on, presence: true
  validate :ends_on_not_before_starts_on

  # Average progress of the key results (0 to 100); 0 while there are none.
  def progress
    return 0 if key_results.empty?

    # fdiv: float division, so 150 / 2 KRs is 75.0 and not an integer-truncated value.
    key_results.sum(&:progress).fdiv(key_results.size).round
  end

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
