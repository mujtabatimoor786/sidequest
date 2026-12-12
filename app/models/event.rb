class Event < ApplicationRecord
  STATUS_LABELS = {
    "collecting" => "Collecting availability",
    "ideas"      => "Choosing ideas",
    "voting"     => "Voting open",
    "confirmed"  => "Confirmed"
  }.freeze

  belongs_to :group
  belongs_to :activity, optional: true # the winning idea

  # Order matters: records that point to participants/activities go first
  before_destroy :clear_winner, prepend: true
  has_one :poll, dependent: :destroy
  has_one :group_chat, dependent: :destroy
  has_one :ai_chat, dependent: :destroy
  has_many :participants, dependent: :destroy
  has_many :activities, dependent: :destroy
  has_many :availabilities, through: :participants

  enum :status, { collecting: 0, ideas: 1, voting: 2, confirmed: 3 }

  validates :name, presence: true, length: { maximum: 60 }

  after_create :set_up_planning

  # Events of the user's groups, plus the open plans they joined as a guest
  scope :visible_to, ->(user) {
    joined = Participant.going.joins(:member, :event)
                        .where(members: { user_id: user.id, role: :guest }, events: { status: :confirmed })
    where(group_id: user.regular_members.select(:group_id)).or(where(id: joined.select(:event_id)))
  }

  # Planned events this user can go to: open plans, and the ones in their own groups.
  # Most people going first, then the soonest.
  scope :trending_for, ->(user) {
    confirmed.where.not(activity_id: nil).where(starts_at: Time.current..)
             .merge(where(open_to_all: true).or(where(group_id: user.regular_members.select(:group_id))))
             .order(Arel.sql("(SELECT COUNT(*) FROM participants WHERE participants.event_id = events.id AND participants.status = 1) DESC"),
                    :starts_at)
  }

  def status_label
    STATUS_LABELS[status]
  end

  # The 14 days shown in the shared calendar. Days that have passed drop off while planning.
  def planning_days(length = 14)
    start = (created_at || Time.current).to_date
    start = [start, Date.current].max unless confirmed?
    (start...(start + length)).to_a
  end

  # { date => number of people free }, without days that have passed while planning
  def availability_counts
    days = confirmed? ? availabilities : availabilities.where(available_on: Date.current..)
    days.group(:available_on).count
  end

  # [date, count] with the most people free (earliest date wins a tie)
  def best_date_with_count
    availability_counts.max_by { |date, count| [count, -date.jd] }
  end

  def best_date
    best_date_with_count&.first
  end

  private

  def set_up_planning
    group.regular_members.find_each { |member| participants.create!(member: member) }
    create_ai_chat!
    create_group_chat!
  end

  def clear_winner
    update_column(:activity_id, nil) if activity_id
  end
end
