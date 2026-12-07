# frozen_string_literal: true

# Devise handles sign up, log in and log out.
Devise.setup do |config|
  config.mailer_sender = "hello@sidequest.app"

  require "devise/orm/active_record"

  config.case_insensitive_keys = [:email]
  config.strip_whitespace_keys = [:email]
  config.skip_session_storage = [:http_auth]
  config.stretches = Rails.env.test? ? 1 : 12
  config.reconfirmable = true
  config.expire_all_remember_me_on_sign_out = true
  config.password_length = 6..128
  config.email_regexp = /\A[^@\s]+@[^@\s]+\z/
  config.reset_password_within = 6.hours

  # Log out with a DELETE request (button_to ... method: :delete)
  config.sign_out_via = :delete

  # Works with Turbo (Rails 7+)
  config.navigational_formats = ["*/*", :html, :turbo_stream]
  config.responder.error_status = :unprocessable_entity
  config.responder.redirect_status = :see_other
end

# Links in "forgot password" emails during development
ActiveSupport.on_load(:action_mailer) do
  self.default_url_options = { host: "localhost", port: 3000 } if Rails.env.development?
end
