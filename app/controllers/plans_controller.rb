# "It's a plan." — the confirmed event
class PlansController < ApplicationController
  include EventScoped

  def show
    return redirect_to(event_path(@event)) unless @event.confirmed? && @event.activity

    @winner = @event.activity
    @votes = @event.poll&.poll_options&.find_by(activity: @winner)&.poll_votes&.count.to_i
    @going = @event.participants.going.includes(member: :user)
    chat = @event.group_chat
    @recent = chat ? chat.group_messages.includes(participant: { member: :user }).order(created_at: :desc).limit(3).reverse : []
  end
end
