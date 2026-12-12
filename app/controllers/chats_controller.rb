# Group chat for an event
class ChatsController < ApplicationController
  include EventScoped
  skip_before_action :members_only!

  def show
    @group_chat = @event.group_chat || @event.create_group_chat!
    @messages = visible_messages(@group_chat).includes(participant: { member: :user }).order(:created_at)
    guests = @event.participants.going.joins(:member).merge(Member.guest).select(:member_id)
    @members = @group.members.regular.or(@group.members.where(id: guests)).includes(:user)
                     .order(Arel.sql("CASE members.role WHEN 1 THEN 0 WHEN 0 THEN 1 ELSE 2 END"), :created_at)
  end
end
