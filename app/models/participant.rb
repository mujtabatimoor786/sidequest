class Participant < ApplicationRecord
  belongs_to :member
  belongs_to :event
  has_many :availabilities, dependent: :destroy
  has_many :poll_votes, dependent: :destroy
  has_many :group_messages, dependent: :destroy

  enum :status, { invited: 0, going: 1, declined: 2 }

  delegate :user, to: :member

  validates :member_id, uniqueness: { scope: :event_id }
  validates :budget, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
end
