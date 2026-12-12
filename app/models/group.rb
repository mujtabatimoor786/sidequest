class Group < ApplicationRecord
  has_secure_token :invite_token

  # events first, so participants are removed before members
  has_many :events, dependent: :destroy
  has_many :members, dependent: :destroy
  has_many :regular_members, -> { regular }, class_name: "Member"
  has_many :users, through: :regular_members

  validates :name, presence: true, length: { maximum: 50 }

  def organiser?(user)
    members.exists?(user: user, role: :organiser)
  end

  def latest_event
    events.max_by(&:created_at)
  end
end
