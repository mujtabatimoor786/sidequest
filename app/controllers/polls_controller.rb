# Step 4: group vote
class PollsController < ApplicationController
  include EventScoped
  before_action :require_organiser!, only: %i[create close]

  def show
    @poll = @event.poll
    return redirect_to(event_ideas_path(@event), alert: "There is no vote yet. Pick some ideas first.") unless @poll

    @options = @poll.poll_options.includes(:activity, poll_votes: { participant: { member: :user } }).order(:id)
    @my_vote = @poll.poll_votes.find_by(participant: @participant)
    @participants = @event.participants.includes(member: :user).order(:id)
    @voter_ids = @poll.poll_votes.pluck(:participant_id)
  end

  # Starts a vote with the ticked ideas
  def create
    activities = @event.activities.where(id: Array(params[:activity_ids]))
    return redirect_to(event_ideas_path(@event), alert: "Tick at least one idea for the vote.") if activities.empty?

    Poll.transaction do
      @event.poll&.destroy!
      poll = Poll.create!(event: @event, closes_at: 24.hours.from_now)
      activities.each { |activity| poll.poll_options.create!(activity: activity) }
      @event.voting!
    end
    redirect_to event_poll_path(@event), notice: "The vote is open! Everyone has 24 hours."
  end

  # Picks the winner and turns it into the plan
  def close
    poll = @event.poll
    return redirect_to(event_ideas_path(@event), alert: "There is no vote yet.") unless poll

    winner = poll.leader
    return redirect_to(event_poll_path(@event), alert: "Nobody has voted yet.") if winner.nil? || winner.poll_votes.empty?

    day = @event.best_date || (Date.current + 7)
    Event.transaction do
      @event.update!(
        activity: winner.activity,
        status: :confirmed,
        starts_at: day.in_time_zone.change(hour: 19),
        location: @event.location.presence || winner.activity.location
      )
      poll.update!(closes_at: Time.current) if poll.open?
      chat = @event.group_chat || @event.create_group_chat!
      chat.group_messages.create!(
        participant: @participant,
        content: "It's a plan! #{winner.activity.name} on #{day.strftime('%A %-d %B')} at 19:00. See you there!"
      )
    end
    flash[:celebrate] = true # confetti, once
    redirect_to event_plan_path(@event), notice: "It's a plan!"
  end
end
