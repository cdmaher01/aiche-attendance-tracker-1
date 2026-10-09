# This file is copied to spec/ when you run 'rails generate rspec:install'
require 'simplecov'
SimpleCov.start 'rails' do
     add_filter '/spec/'
     add_filter 'app/jobs/application_job.rb'
     add_filter 'app/mailers/application_mailer.rb'

     # Story-scoped coverage: report only app files whose path contains one of the
     # comma-separated patterns, so a single story's spec can show its own coverage.
     # Example (US-15):
     #   COVERAGE_ONLY=event_summary,event_summaries \
     #     bundle exec rspec spec/requests/us15_event_summary_spec.rb
     # Leave COVERAGE_ONLY unset for a normal full-suite report.
     coverage_only = ENV.fetch('COVERAGE_ONLY', '').split(',').map(&:strip).reject(&:empty?)
     if coverage_only.any?
          add_filter do |source|
               coverage_only.none? { |pattern| source.filename.include?(pattern) }
          end
     end
end

require 'spec_helper'
ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'
# Prevent database truncation if the environment is production
abort("The Rails environment is running in production mode!") if Rails.env.production?
# Uncomment the line below in case you have `--require rails_helper` in the `.rspec` file
# that will avoid rails generators crashing because migrations haven't been run yet
# return unless Rails.env.test?
require 'rspec/rails'
# Add additional requires below this line. Rails is not loaded until this point!

# --- AIChE: code coverage ---
# During a coverage run (spec/coverage_helper.rb), load every app file so SimpleCov
# reports on all of them, not just the ones a test happened to touch.
# Normal test runs skip this and start faster.
Rails.application.eager_load! if defined?(SimpleCov)

# --- AIChE: Google OAuth ---
# Never contact Google in tests; the OAuth callback returns OmniAuth.config.mock_auth instead.
OmniAuth.config.test_mode = true

# Requires supporting ruby files with custom matchers and macros, etc, in
# spec/support/ and its subdirectories. Files matching `spec/**/*_spec.rb` are
# run as spec files by default. This means that files in spec/support that end
# in _spec.rb will both be required and run as specs, causing the specs to be
# run twice. It is recommended that you do not name files matching this glob to
# end with _spec.rb. You can configure this pattern with the --pattern
# option on the command line or in ~/.rspec, .rspec or `.rspec-local`.
#
# The following line is provided for convenience purposes. It has the downside
# of increasing the boot-up time by auto-requiring all files in the support
# directory. Alternatively, in the individual `*_spec.rb` files, manually
# require only the support files necessary.
#
# Rails.root.glob('spec/support/**/*.rb').sort_by(&:to_s).each { |f| require f }

# --- AIChE: shared spec helpers ---
# Enabled so spec/support/auth_helpers.rb (create_member, sign_in_as, etc.) is loaded.
Rails.root.glob('spec/support/**/*.rb').sort_by(&:to_s).each { |file| require file }

# Ensures that the test database schema matches the current schema file.
# If there are pending migrations it will invoke `db:test:prepare` to
# recreate the test database by loading the schema.
# If you are not using ActiveRecord, you can remove these lines.
begin
     ActiveRecord::Migration.maintain_test_schema!
   rescue ActiveRecord::PendingMigrationError => e
        abort e.to_s.strip
end
RSpec.configure do |config|
     # Remove this line if you're not using ActiveRecord or ActiveRecord fixtures
     config.fixture_paths = [
       Rails.root.join('spec/fixtures')
     ]

     # If you're not using ActiveRecord, or you'd prefer not to run each of your
     # examples within a transaction, remove the following line or assign false
     # instead of true.
     config.use_transactional_fixtures = true

     # You can uncomment this line to turn off ActiveRecord support entirely.
     # config.use_active_record = false

     # RSpec Rails uses metadata to mix in different behaviours to your tests,
     # for example enabling you to call `get` and `post` in request specs. e.g.:
     #
     #     RSpec.describe UsersController, type: :request do
     #       # ...
     #     end
     #
     # The different available types are documented in the features, such as in
     # https://rspec.info/features/8-0/rspec-rails
     #
     # You can also infer these behaviours automatically by location, e.g.
     # /spec/models would pull in the same behaviour as `type: :model` but this
     # behaviour is considered legacy and will be removed in a future version.
     #
     # To enable this behaviour uncomment the line below.
     # config.infer_spec_type_from_file_location!

     # Filter lines from Rails gems in backtraces.
     config.filter_rails_from_backtrace!
     # arbitrary gems may also be filtered via:
     # config.filter_gems_from_backtrace("gem name")

     # --- AIChE: authentication test helpers (US-4, US-23) ---
     # Makes create_member, mock_google_auth, sign_in_with_google and sign_in_as
     # available in every spec (request specs use them to sign in; model specs use create_member).
     config.include AuthHelpers

     # Reset the fake Google account after each test so one test's sign-in can't leak into the next.
     config.after { OmniAuth.config.mock_auth[:google_oauth2] = nil }
end
