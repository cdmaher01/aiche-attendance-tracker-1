require 'rails_helper'

RSpec.describe "Events", type: :request do
     before { host! "localhost" }
     describe "GET /events/:id" do
          let(:member) { Member.create!(first_name: "Test", last_name: "User",
                                        email: "test@tamu.edu", role: "Member") }
          let(:admin)  { Member.create!(first_name: "Admin", last_name: "User",
                                        email: "admin@tamu.edu", role: "Admin") }
          let(:event)  { Event.create!(
            event_name:     "Test Event",
            event_time:     DateTime.now + 1.day,
            event_location: "TEST ROOM",
            event_info:     "A test event",
            event_type:     "Social"
          )}

          context "when logged in as a member" do
               before do
                    sign_in_as(member)
                    follow_redirect!
               end

               it "T-20.1: returns http success for a valid event" do
                    get "/events/#{event.id}"
                    expect(response).to have_http_status(:success)
               end

               it "T-20.1: displays the event name" do
                    get "/events/#{event.id}"
                    expect(response.body).to include("Test Event")
               end

               it "T-20.1: displays the event time" do
                    get "/events/#{event.id}"
                    expect(response.body).to include("Date & Time")
               end

               it "T-20.1: displays the event location" do
                    get "/events/#{event.id}"
                    expect(response.body).to include("TEST ROOM")
               end

               it "T-20.1: displays the event type" do
                    get "/events/#{event.id}"
                    expect(response.body).to include("Social")
               end

               it "T-20.1: displays the event description" do
                    get "/events/#{event.id}"
                    expect(response.body).to include("A test event")
               end

               it "returns 404 for a nonexistent event" do
                    get "/events/-1"
                    expect(response).to have_http_status(:not_found)
               end

               it "T-20.1: hides attendance table from non-admin" do
                    get "/events/#{event.id}"
                    expect(response.body).not_to include("<h2>Attendance")
               end
          end

          context "when admin is logged in" do
               before do
                    get admin_login_path
                    sign_in_as(admin)
                    follow_redirect!
               end

               it "T-20.1: displays attendance table when admin is logged in" do
                    get "/events/#{event.id}"
                    expect(response.body).to include("<h2>Attendance")
               end
          end
     end
end
