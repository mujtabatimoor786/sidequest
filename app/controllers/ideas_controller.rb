# Step 3: planning assistant + list of activity ideas
class IdeasController < ApplicationController
  include EventScoped
  before_action :require_organiser!, only: :generate
  # Every request costs money, so one person can't run up the bill
  rate_limit to: 15, within: 1.hour, only: :generate, by: -> { current_user.id },
             with: -> { redirect_to event_ideas_path(params[:event_id]), alert: "That's a lot of ideas! Try again in an hour, or add your own." }

  def show
    @messages = @event.ai_chat ? @event.ai_chat.ai_messages.order(:created_at) : AiMessage.none
    @activities = @event.activities.order(:created_at)
    @assistant_ready = PlanningAssistant.configured?
  end

  # Asks the AI for 4 ideas and saves them as activities
  def generate
    ideas = PlanningAssistant.new(@event).ideas(mood: params[:mood])
    Activity.transaction do
      ideas.each { |attributes| @event.activities.create!(attributes) }
      @event.ideas! if @event.collecting?
      ai_chat = @event.ai_chat || @event.create_ai_chat!
      ai_chat.ai_messages.create!(
        role: "assistant",
        content: "Here #{ideas.one? ? "is 1 idea" : "are #{ideas.size} ideas"} that fit everyone's dates, budgets and preferences: " \
                 "#{ideas.map { |idea| idea[:name] }.to_sentence}. Tick the ones you like and send them to the group vote."
      )
    end
    redirect_to event_ideas_path(@event), notice: "#{ideas.size} new ideas from the planning assistant."
  rescue PlanningAssistant::NotConfigured => e
    redirect_to event_ideas_path(@event), alert: e.message
  rescue StandardError => e
    Rails.logger.error(e.full_message)
    redirect_to event_ideas_path(@event), alert: "The planning assistant couldn't answer. Try again, or add your own idea."
  end
end
