# Google OAuth sign-in. Credentials come from GOOGLE_CLIENT_ID / GOOGLE_CLIENT_SECRET
# (.env locally, `heroku config:set` in production). Never commit them.
Rails.application.config.middleware.use OmniAuth::Builder do
  provider :google_oauth2,
           ENV["GOOGLE_CLIENT_ID"],
           ENV["GOOGLE_CLIENT_SECRET"],
           { scope: "email,profile", prompt: "select_account" }
end

# Only POST may start the OAuth flow (CSRF protection via omniauth-rails_csrf_protection).
OmniAuth.config.allowed_request_methods = [ :post ]

# Send failures (e.g., user clicks "Cancel" on Google) to /auth/failure in every
# environment instead of raising in development.
OmniAuth.config.on_failure = proc { |env| OmniAuth::FailureEndpoint.new(env).redirect_to_failure }
OmniAuth.config.logger = Rails.logger
