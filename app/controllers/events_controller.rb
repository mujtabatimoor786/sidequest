class EventsController < ApplicationController
  before_action :set_group, only: %i[new create]

  def new
    @event = @group.events.new
  end

  def create
    @event = @group.events.new(event_params)
    if @event.save
      redirect_to event_availability_path(@event), notice: "Event created! Now everyone can add when they're free."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # /events/:id sends you to the step the event is at
  def show
    event = Event.joins(group: :members).where(members: { user_id: current_user.id }).find(params[:id])
    redirect_to helpers.event_step_path(event)
  end

  private

  def set_group
    @group = current_user.groups.find(params[:group_id])
  end

  def event_params
    params.require(:event).permit(:name, :description, :location)
  end
end
