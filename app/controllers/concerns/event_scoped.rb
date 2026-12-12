# Shared by every controller nested under /events/:event_id
# Loads the event (only if the user may see it) and the user's participant row.
# Guests of an open plan are kept out, unless a controller skips members_only!
module EventScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_event
    before_action :members_only!
    helper_method :organiser?, :guest?
  end

  private

  def set_event
    @event = Event.visible_to(current_user).find(params[:event_id])
    @group = @event.group
    @member = @group.members.find_by!(user: current_user)
    @participant = @event.participants.find_or_create_by!(member: @member)
  end

  def organiser?
    @group.organiser?(current_user)
  end

  def guest?
    @member.guest?
  end

  def members_only!
    redirect_to event_plan_path(@event), alert: "Only the group can see that page." if guest?
  end

  # Guests don't see what the group wrote before they joined
  def visible_messages(chat)
    guest? ? chat.group_messages.where(created_at: @participant.created_at..) : chat.group_messages
  end

  def require_organiser!
    return if organiser?

    redirect_to event_path(@event), alert: "Only the group organiser can do that."
  end
end
