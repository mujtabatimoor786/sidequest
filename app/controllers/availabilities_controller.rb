# Step 2: shared calendar + budget + preferences
class AvailabilitiesController < ApplicationController
  include EventScoped

  def show
    @days = @event.planning_days
    # current user first, then everyone else
    @participants = @event.participants.includes(:availabilities, member: :user)
                          .sort_by { |p| [p == @participant ? 0 : 1, p.id] }
    @best = @event.best_date_with_count
  end

  def update
    dates = Array(params[:dates]).filter_map { |value| Date.iso8601(value) rescue nil }.uniq & @event.planning_days

    Participant.transaction do
      @participant.availabilities.destroy_all
      dates.each { |day| @participant.availabilities.create!(available_on: day) }
      @participant.update!(
        budget: params[:budget].presence,
        preferences: params[:preferences].to_s.strip.presence,
        status: :going
      )
    end

    redirect_to event_availability_path(@event), notice: "Saved! The group can see when you're free."
  rescue ActiveRecord::RecordInvalid => e
    redirect_to event_availability_path(@event), alert: e.record.errors.full_messages.to_sentence
  end
end
