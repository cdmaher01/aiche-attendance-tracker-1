# SimpleCov code-coverage setup. Loaded ONLY when you ask for a coverage run:
#
#   bundle exec rspec --require coverage_helper
#
# `--require` loads this file before any spec file (and so before Rails), which
# SimpleCov needs in order to see every line of app code as it loads.
require "simplecov"

SimpleCov.start "rails" do
     # Fail the run if any app/ or lib/ line is untested.
     # Checking one spec file? Add MIN_COVERAGE=0 so partial coverage doesn't fail the run.
     minimum_coverage ENV.fetch("MIN_COVERAGE", 100).to_i
end
