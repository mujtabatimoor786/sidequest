# Chat with the planning assistant
class AiMessagesController < ApplicationController
  include EventScoped
  rate_limit to: 40, within: 1.hour, by: -> { current_user.id },
             with: -> { redirect_to event_ideas_path(params[:event_id]), alert: "The assistant needs a break. Try again in an hour." }

  def create
    content = params[:content].to_s.strip
    return redirect_to(event_ideas_path(@event), alert: "Type a message first.") if content.blank?

    ai_chat = @event.ai_chat || @event.create_ai_chat!
    ai_chat.ai_messages.create!(role: "user", content: content.first(2000))

    answer = PlanningAssistant.new(@event).reply(ai_chat)
    ai_chat.ai_messages.create!(role: "assistant", content: answer)

    redirect_to event_ideas_path(@event)
  rescue PlanningAssistant::NotConfigured => e
    redirect_to event_ideas_path(@event), alert: e.message
  rescue StandardError => e
    Rails.logger.error(e.full_message)
    redirect_to event_ideas_path(@event), alert: "The planning assistant couldn't answer. Please try again."
  end
end
