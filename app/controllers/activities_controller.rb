# Anyone in the group can add their own idea (works without an API key too)
class ActivitiesController < ApplicationController
  include EventScoped

  def create
    activity = @event.activities.new(activity_params)
    if activity.save
      @event.ideas! if @event.collecting?
      redirect_to event_ideas_path(@event), notice: "Idea added: #{activity.name}"
    else
      redirect_to event_ideas_path(@event), alert: activity.errors.full_messages.to_sentence
    end
  end

  private

  def activity_params
    params.require(:activity).permit(:name, :description, :price_per_person, :duration_minutes, :location)
  end
end
