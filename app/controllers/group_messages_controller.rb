class GroupMessagesController < ApplicationController
  include EventScoped
  skip_before_action :members_only!

  def create
    content = params[:content].to_s.strip
    if content.present?
      chat = @event.group_chat || @event.create_group_chat!
      chat.group_messages.create!(participant: @participant, content: content.first(1000))
    end
    redirect_to event_chat_path(@event)
  end
end
