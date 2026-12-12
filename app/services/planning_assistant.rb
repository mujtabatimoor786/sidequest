require "json"

# Talks to the AI model (OpenAI, Anthropic or Gemini) through the ruby_llm gem.
# The API key is read from .env — see .env.example.
class PlanningAssistant
  class Error < StandardError; end
  class NotConfigured < Error; end

  KEYS = %w[OPENAI_API_KEY ANTHROPIC_API_KEY GEMINI_API_KEY].freeze
  IDEA_FIELDS = %w[name description price_per_person duration_minutes location].freeze

  # Moods the organiser can pick before asking for ideas
  MOODS = {
    "surprise" => ["Surprise us", "a varied mix, with at least one unusual idea"],
    "chill"    => ["Chill",       "relaxed and easy to talk during, with little effort"],
    "active"   => ["Active",      "physical or sporty, and fine for beginners"],
    "food"     => ["Food",        "built around eating, cooking or tasting something"],
    "outdoors" => ["Outdoors",    "outside, with a backup in case of bad weather"],
    "creative" => ["Creative",    "making or learning something together"],
    "cheap"    => ["Low budget",  "free or under 10 euros per person"]
  }.freeze

  # Button => the question it sends
  QUICK_QUESTIONS = {
    "Best day?"         => "Which day works best, and why?",
    "Cheaper"           => "Can you suggest something cheaper?",
    "What if it rains?" => "What if it rains?",
    "Suits everyone?"   => "Do the ideas on the list suit everyone's preferences?"
  }.freeze

  def self.configured?
    KEYS.any? { |key| ENV[key].present? }
  end

  def initialize(event)
    @event = event
  end

  # Answers the newest user message, using the earlier messages as history
  def reply(ai_chat)
    history = ai_chat.ai_messages.order(:created_at).to_a
    question = history.pop
    raise Error, "There is no question to answer." unless question&.role == "user"

    chat = new_chat
    history.each { |message| chat.add_message(role: message.role.to_sym, content: message.content) }
    chat.ask(question.content).content.to_s.strip
  end

  # Returns an array of hashes ready for Activity.create!
  def ideas(count: 4, mood: nil)
    text = new_chat.ask(ideas_prompt(count, mood)).content.to_s
    json = text[/\[.*\]/m]
    raise Error, "The assistant did not send a list of ideas. Please try again." unless json

    JSON.parse(json).first(count).filter_map do |idea|
      next unless idea.is_a?(Hash) && idea["name"].present?

      attributes = idea.slice(*IDEA_FIELDS).transform_keys(&:to_sym)
      attributes[:price_per_person] = attributes[:price_per_person].to_i if attributes[:price_per_person]
      attributes[:duration_minutes] = attributes[:duration_minutes].to_i if attributes[:duration_minutes]
      attributes
    end
  rescue JSON::ParserError
    raise Error, "The assistant's ideas could not be read. Please try again."
  end

  private

  def new_chat
    raise NotConfigured, "No API key found. Add your key to the .env file and restart the server." unless self.class.configured?

    RubyLLM.chat(model: model).with_instructions(instructions)
  end

  def model
    ENV["LLM_MODEL"].presence || default_model
  end

  def default_model
    if ENV["OPENAI_API_KEY"].present? then "gpt-4o-mini"
    elsif ENV["ANTHROPIC_API_KEY"].present? then "claude-haiku-4-5"
    else "gemini-2.0-flash"
    end
  end

  def instructions
    participants = @event.participants.includes(:availabilities, member: :user)
    lines = participants.map do |person|
      days = person.availabilities.map { |a| a.available_on.strftime("%a %-d %b") }.join(", ").presence || "not shared yet"
      "- #{person.user.display_name}: budget #{person.budget ? "€#{person.budget}" : 'not set'}; " \
        "preferences: #{person.preferences.presence || 'none'}; free on: #{days}"
    end
    best = @event.best_date_with_count
    best_text = best ? "#{best.first.strftime('%A %-d %B')} (#{best.last} of #{participants.size} people free)" : "unknown"

    <<~PROMPT
      You are the SideQuest planning assistant. You help a group of friends agree on an activity everyone will enjoy.

      Group: #{@event.group.name}
      Event: #{@event.name}
      Description: #{@event.description.presence || 'none'}
      Area: #{@event.location.presence || 'not set'}
      Best date so far: #{best_text}
      Participants:
      #{lines.join("\n")}

      Rules:
      - Stay within the lowest budget per person.
      - Respect every preference (food, accessibility, timing).
      - Suggest kinds of places and realistic price estimates; do not invent exact venue names.
      - Keep replies short, friendly and practical.
    PROMPT
  end

  def ideas_prompt(count, mood)
    taken = @event.activities.pluck(:name)
    <<~PROMPT
      Suggest #{count} different activities for this group.
      Mood: #{MOODS.fetch(mood, MOODS["surprise"]).last}.
      #{"Already on the list, so do not repeat: #{taken.join('; ')}." if taken.any?}
      Reply with ONLY a JSON array and no other text. Each item must have:
      "name" (string), "description" (one sentence on why it fits this group),
      "price_per_person" (integer, euros), "duration_minutes" (integer),
      "location" (string, area or type of venue).
    PROMPT
  end
end
