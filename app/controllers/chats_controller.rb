# Group chat for an event
class ChatsController < ApplicationController
  include EventScoped

  def show
    @group_chat = @event.group_chat || @event.create_group_chat!
    @messages = @group_chat.group_messages.includes(participant: { member: :user }).order(:created_at)
    @members = @group.members.includes(:user).order(role: :desc, created_at: :asc)
  end
end
