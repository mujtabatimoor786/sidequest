# Makes a new invite link for a group. The old link stops working.
class InviteLinksController < ApplicationController
  def update
    group = current_user.groups.find(params[:group_id])
    return redirect_to(group, alert: "Only the group organiser can do that.") unless group.organiser?(current_user)

    group.regenerate_invite_token
    redirect_to group, notice: "You have a new invite link. The old one no longer works."
  end
end
