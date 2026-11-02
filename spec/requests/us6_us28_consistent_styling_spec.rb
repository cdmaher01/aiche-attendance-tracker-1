require "rails_helper"

RSpec.describe "Consistent application styling", type: :request do
     before { host! "localhost" }

     let!(:admin) { create_member(email: "style-admin@example.com", role: "Admin") }
     let!(:member) { create_member(email: "style-member@example.com") }
     let!(:event_type) { EventType.find_or_create_by!(event_type: "Social") }
     let!(:event) do
          Event.create!(
            event_name: "Styling test event",
            event_time: 1.day.ago,
            event_location: "ZACH 102",
            event_info: "A styling test",
            event_type: event_type
          )
     end

     def expect_styled_page(*selectors)
          expect(response).to have_http_status(:success)

          document = Nokogiri::HTML(response.body)
          expect(document.at_css("main.container")).not_to be_nil
          expect(document.at_css('link[rel="stylesheet"][href*="application"]')).not_to be_nil
          expect(document.at_css("main .card")).not_to be_nil
          selectors.each do |selector|
               expect(document.at_css(selector)).not_to be_nil,
"Expected #{selector} on #{request.path}"
          end
     end

     it "defines the shared visual styles in the application stylesheet" do
          stylesheet = Rails.root.join("app/assets/stylesheets/application.css").read

          expect(stylesheet).to match(/--brand:\s*#500000/)
          expect(stylesheet).to include(".card {", ".button {", ".events-table {")
     end

     it "uses the shared layout and card styling on public pages" do
          [
            [ root_path, ".button" ],
            [ login_path, ".button" ],
            [ admin_login_path, ".button" ]
          ].each do |path, selector|
               get path
               expect_styled_page(selector)
          end
     end

     it "uses shared styles and page components across member and event pages" do
          sign_in_as(member)

          [
            [ dashboard_path, ".filter-fields" ],
            [ events_path, ".events-filters" ],
            [ event_path(event), "h1" ]
          ].each do |path, selector|
               get path
               expect_styled_page(selector)
          end
     end

     it "uses shared styles and page components across administrator pages" do
          sign_in_as(admin)

          [
            [ admin_dashboard_path, ".button" ],
            [ admin_event_summary_path, ".summary-stats" ],
            [ admin_roster_index_path, ".roster-table" ],
            [ admin_roster_path(member), ".member-details" ],
            [ event_path(event), ".event-attendance-form" ],
            [ admin_events_path, ".events-table" ],
            [ new_admin_event_path, ".event-form" ],
            [ edit_admin_event_path(event), ".event-form" ],
            [ new_admin_member_path, ".member-form" ],
            [ edit_admin_member_path(member), ".member-form" ],
            [ admin_privileges_path, ".events-table" ]
          ].each do |path, selector|
               get path
               expect_styled_page(selector)
          end
     end
end
