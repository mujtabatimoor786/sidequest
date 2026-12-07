class Member < ApplicationRecord
  belongs_to :user
  belongs_to :group
  has_many :participants, dependent: :destroy

  enum :role, { member: 0, organiser: 1 }

  validates :user_id, uniqueness: { scope: :group_id }

  after_create :join_open_events

  private

  # Someone who joins later is added to every event that is still being planned
  def join_open_events
    group.events.where.not(status: :confirmed).find_each do |event|
      event.participants.find_or_create_by!(member: self)
    end
  end
end
