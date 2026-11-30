class KeyResult < ApplicationRecord
  belongs_to :objective
  # The history of the key result, newest first; it goes away with the key result.
  has_many :check_ins, -> { newest_first }, dependent: :destroy

  # A new key result starts where it starts: current = start, until check-ins move it.
  before_validation :default_current_value, on: :create

  validates :title, presence: true
  validates :start_value, :target_value, :current_value, presence: true, numericality: true
  validate :target_differs_from_start

  # How far current_value went from start_value toward target_value, as a whole percentage
  # between 0 and 100. Works for decreasing targets too (e.g. churn from 10% down to 5%):
  # numerator and denominator are both negative, so the ratio stays positive.
  def progress
    ratio = (current_value - start_value) / (target_value - start_value)
    (ratio.clamp(0, 1) * 100).round
  end

  private
    def default_current_value
      self.current_value = start_value if current_value.nil?
    end

    # progress divides by (target - start), so they can never be equal.
    def target_differs_from_start
      return if start_value.nil? || target_value.nil?

      errors.add(:target_value, :same_as_start) if target_value == start_value
    end
end
