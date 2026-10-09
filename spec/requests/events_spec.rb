require 'rails_helper'

RSpec.describe "Events", type: :request do
     describe "GET /events/:id" do
          let(:event) { Event.create!(
            event_name: "Test Event",
            event_time: DateTime.now + 1.day,
            event_location: "TEST ROOM",
            event_info: "A test event",
            event_type: "Social"
          )}

          it "returns http success" do
               get "/events/#{event.id}"
               expect(response).to have_http_status(:success)
          end

          it "displays the event name" do
               get "/events/#{event.id}"
               expect(response.body).to include("Test Event")
          end

          it "returns 404 for a nonexistent event" do
               get "/events/-1"
               expect(response).to have_http_status(:not_found)
          end

          xcontext "when admin is logged in" do
               # add once OAuth branch is merged and admin login helper is available
               it "displays the attendance table" do
                    pending "needs to merge with OAuth"
                    # stub current_user as admin here
                    get "/events/#{event.id}"
                    expect(response.body).to include("Attendance")
               end
          end

          xcontext "when not logged in" do
               it "does not display the attendance table" do
                    pending "needs to merge with OAuth"
                    get "/events/#{event.id}"
                    expect(response.body).not_to include("Attendance")
               end
          end
     end
end
