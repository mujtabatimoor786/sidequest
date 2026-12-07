# AI provider keys come from the .env file (see .env.example).
# Only one key is needed.
RubyLLM.configure do |config|
  config.openai_api_key    = ENV["OPENAI_API_KEY"].presence
  config.anthropic_api_key = ENV["ANTHROPIC_API_KEY"].presence
  config.gemini_api_key    = ENV["GEMINI_API_KEY"].presence
end
