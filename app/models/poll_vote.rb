class PollVote < ApplicationRecord
  belongs_to :poll
  belongs_to :poll_option
  belongs_to :participant

  validates :participant_id, uniqueness: { scope: :poll_id, message: "has already voted" }
  validate :option_belongs_to_poll

  private

  def option_belongs_to_poll
    errors.add(:poll_option, "is not part of this poll") if poll_option && poll_option.poll_id != poll_id
  end
end
