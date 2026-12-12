class Member < ApplicationRecord
  belongs_to :user
  belongs_to :group
  has_many :participants, dependent: :destroy

  # A guest joined one open plan. They see that plan and its chat, not the rest of the group.
  enum :role, { member: 0, organiser: 1, guest: 2 }

  scope :regular, -> { where.not(role: :guest) }

  validates :user_id, uniqueness: { scope: :group_id }

  after_create :join_open_events, unless: :guest?

  # Someone who joins later is added to every event that is still being planned
  def join_open_events
    group.events.where.not(status: :confirmed).find_each do |event|
      event.participants.find_or_create_by!(member: self)
    end
  end
end
