class PollVotesController < ApplicationController
  include EventScoped

  # One vote per person; voting again changes your vote
  def create
    poll = @event.poll
    return redirect_to(event_path(@event), alert: "Voting is closed.") unless poll && @event.voting?

    option = poll.poll_options.find(params[:poll_option_id])
    vote = poll.poll_votes.find_or_initialize_by(participant: @participant)
    vote.update!(poll_option: option)
    @participant.going! unless @participant.going?

    redirect_to event_poll_path(@event), notice: "You voted for #{option.activity.name}."
  end
end
