# "It's a plan." — the confirmed event
class PlansController < ApplicationController
  include EventScoped
  skip_before_action :members_only!
  before_action :require_organiser!, only: :update

  def show
    return redirect_to(event_path(@event)) unless @event.confirmed? && @event.activity

    @winner = @event.activity
    @votes = @event.poll&.poll_options&.find_by(activity: @winner)&.poll_votes&.count.to_i
    @going = @event.participants.going.includes(member: :user)
    chat = @event.group_chat
    @recent = chat ? visible_messages(chat).includes(participant: { member: :user }).order(created_at: :desc).limit(3).reverse : []

    respond_to do |format|
      format.html
      format.ics { send_data CalendarFile.new(@event).to_s, filename: "#{@event.name.parameterize.presence || "plan"}.ics", type: "text/calendar" }
    end
  end

  # The organiser opens the plan to people outside the group, or closes it again
  def update
    open = params[:open_to_all] == "1"
    @event.update!(open_to_all: open)
    redirect_to event_plan_path(@event),
                notice: open ? "Your plan is open. New people can join it from their Groups page." : "Your plan is closed to new people."
  end
end
