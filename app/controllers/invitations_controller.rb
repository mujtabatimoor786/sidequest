# /join/:token — the invite link. Devise sends logged-out users to log in first
# and brings them back here afterwards.
class InvitationsController < ApplicationController
  def show
    group = Group.find_by!(invite_token: params[:token])
    group.members.find_or_create_by!(user: current_user)
    redirect_to group, notice: "You're in! Welcome to #{group.name}."
  end
end
