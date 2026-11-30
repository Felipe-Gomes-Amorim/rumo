class Team < ApplicationRecord
  # restrict_with_error: destroying a team that still has members fails with an error
  # instead of leaving users pointing to a missing team.
  has_many :users, dependent: :restrict_with_error
  has_many :objectives, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { case_sensitive: false }
end
