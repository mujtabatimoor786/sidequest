# Going to a plan, or not
class AttendancesController < ApplicationController
  # Someone from outside the group joins as a guest of this plan only
  def create
    event = Event.trending_for(current_user).find_by(id: params[:event_id])
    return redirect_to(groups_path, alert: "That plan isn't open any more.") unless event

    Member.transaction do
      member = event.group.members.create_with(role: :guest).find_or_create_by!(user: current_user)
      event.participants.find_or_create_by!(member: member).going!
    end
    redirect_to event_plan_path(event), notice: "You're going! Say hi in the group chat."
  end

  def destroy
    event = Event.visible_to(current_user).confirmed.find(params[:event_id])
    member = event.group.members.find_by!(user: current_user)
    event.participants.find_or_create_by!(member: member).declined!
    redirect_to member.guest? ? groups_path : event_plan_path(event), notice: "Okay, you're not going to #{event.name}."
  end
end
