# Shared by every controller nested under /events/:event_id
# Loads the event (only if the user is in its group) and the user's participant row.
module EventScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_event
    helper_method :organiser?
  end

  private

  def set_event
    @event = Event.joins(group: :members)
                  .where(members: { user_id: current_user.id })
                  .find(params[:event_id])
    @group = @event.group
    member = @group.members.find_by!(user: current_user)
    @participant = @event.participants.find_or_create_by!(member: member)
  end

  def organiser?
    @group.organiser?(current_user)
  end

  def require_organiser!
    return if organiser?

    redirect_to event_path(@event), alert: "Only the group organiser can do that."
  end
end
