# /join/:token — the invite link.
# Logged out: a welcome page that says who is inviting you. Signing up or logging in
# from there comes back here. Logged in: join, then go to what the group is planning.
class InvitationsController < ApplicationController
  skip_before_action :authenticate_user!

  def show
    @group = Group.find_by(invite_token: params[:token])
    return render(:expired, status: :not_found) unless @group
    return welcome unless user_signed_in?

    member = @group.members.find_or_create_by!(user: current_user)
    new_here = member.previously_new_record? || member.guest?
    if member.guest? # came in through an open plan, now invited to the whole group
      member.member!
      member.join_open_events
    end
    event = @group.events.where.not(status: :confirmed).order(created_at: :desc).first ||
            @group.events.confirmed.where(starts_at: Time.current..).order(:starts_at).first
    notice = new_here ? "You're in! Welcome to #{@group.name}." : "You're already in #{@group.name}."
    redirect_to event || @group, notice: notice
  end

  private

  def welcome
    store_location_for(:user, join_path(@group.invite_token))
    @members = @group.regular_members.includes(:user).order(role: :desc, created_at: :asc)
  end
end
