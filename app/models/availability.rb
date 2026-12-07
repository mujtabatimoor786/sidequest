class Availability < ApplicationRecord
  belongs_to :participant

  validates :available_on, presence: true, uniqueness: { scope: :participant_id }
end
