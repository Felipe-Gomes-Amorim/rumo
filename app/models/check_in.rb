class CheckIn < ApplicationRecord
  belongs_to :key_result
  belongs_to :user

  scope :newest_first, -> { order(checked_on: :desc, id: :desc) }

  validates :value, presence: true, numericality: true
  validates :checked_on, presence: true
  validate :checked_on_not_in_future

  # after_create runs inside the same database transaction as the INSERT: if updating the
  # key result fails, the check-in is rolled back too, so the two never disagree.
  after_create :update_key_result_current_value

  private
    def checked_on_not_in_future
      return if checked_on.blank?

      errors.add(:checked_on, :in_future) if checked_on > Date.current
    end

    # The current value is the one from the most recent check-in by date, so a check-in
    # registered late (with an older date) goes into the history without overwriting it.
    def update_key_result_current_value
      latest_value = CheckIn.where(key_result_id: key_result_id).newest_first.pick(:value)
      key_result.update!(current_value: latest_value)
    end
end
