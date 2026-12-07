class Poll < ApplicationRecord
  belongs_to :event
  # votes first: they point to options
  has_many :poll_votes, dependent: :destroy
  has_many :poll_options, dependent: :destroy

  def open?
    closes_at.nil? || closes_at.future?
  end

  # The option with the most votes (first created wins a tie)
  def leader
    poll_options.includes(:poll_votes).order(:id).max_by { |option| option.poll_votes.size }
  end
end
