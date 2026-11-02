require "rails_helper"

# Not part of US-14 / US-21. These close the two lines that were already uncovered before
# US-14/US-21 (admin "New event" page; Add Attendee error path) so the full suite reaches
# 100% SimpleCov line coverage.
RSpec.describe "Pre-existing coverage gaps (closed alongside US-14 / US-21)", type: :request do
     let!(:admin) do
          create_member(email: "admin@tamu.edu", role: "President", first_name: "Avery",
                        last_name: "Adams")
     end
     let!(:event) do
          Event.create!(event_name: "Fall General Meeting", event_time: 1.day.ago,
                        event_type: "General Meeting")
     end

     before { sign_in_as(admin) }

     it "COV-1 (sunny): An admin can open the New event page" do
          get new_admin_event_path

          expect(response).to have_http_status(:ok)
          expect(response.body).to include("<form")
     end

     it "COV-2 (rainy): Adding an attendee with an invalid classification shows the error " \
        "and records nothing" do
          # The Add Attendee form offers "Super Senior", but Member only accepts
          # Freshman, Sophomore, Junior, Senior, or Graduate (US-15 AC-15.4).
          expect {
               post event_attendances_path(event), params: {
                 email: "new.person@tamu.edu", first_name: "New", last_name: "Person",
                 classification: "Super Senior", major: "CHEN"
               }
          }.not_to change { [ Member.count, Attendance.count ] }

          expect(response).to redirect_to(event_path(event))
          expect(flash[:alert])
            .to start_with("Error: Validation failed: Classification must be one of")
     end
end
