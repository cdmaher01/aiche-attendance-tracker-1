require "rails_helper"

# US-3: As an AIChE Member, I want to view my own attendance history,
# so that I can track my participation and make sure it's recorded accurately.
RSpec.describe "US-3 Member attendance history", type: :request do
     let!(:member) { create_member(email: "ada@example.com", first_name: "Ada") }
     let!(:other_member) { create_member(email: "grace@example.com", first_name: "Grace") }

     def create_event(name, time:)
          Event.create!(event_name: name, event_time: time, event_location: "ZACH 102",
                        event_info: "#{name} details", event_type: "General Meeting")
     end

     def record_attendance(member, event, time:)
          Attendance.create!(member:, event:, time_of_check_in: time,
                             role_at_time_of_check_in: "Member")
     end

     describe "AC-3.1: I can view a full list of everything I've been to" do
          let!(:older_event) {
 create_event("Older Meeting", time: Time.zone.local(2025, 3, 10, 18)) }
          let!(:newer_event) {
 create_event("Newer Meeting", time: Time.zone.local(2025, 4, 10, 18)) }

          # T-3.1.1 (sunny): Two historical events show the count and accurate Event, Location, Date & Time, newest first.
          it "T-3.1.1 lists two attended events with accurate information, newest first" do
               record_attendance(member, older_event, time: Time.zone.local(2025, 3, 10, 17, 45))
               record_attendance(member, newer_event, time: Time.zone.local(2025, 4, 10, 17, 45))
               sign_in_as(member)

               get dashboard_path

               expect(response).to have_http_status(:ok)
               expect(response.body).to include("My Attendance", "Showing 2 attendance records")
               expect(response.body).to include("Newer Meeting", "Thu, Apr 10, 2025 · 6:00 PM",
   "ZACH 102")
               expect(response.body).to include("Older Meeting", "Mon, Mar 10, 2025 · 6:00 PM")
               expect(response.body.index("Newer Meeting")).to be < response.body.index("Older Meeting")
          end

          # T-3.1.2 (sunny): Each attended event row also shows its own check-in time.
          it "T-3.1.2 shows the count and each event's own check-in time" do
               record_attendance(member, older_event, time: Time.zone.local(2025, 3, 10, 17, 40))
               record_attendance(member, newer_event, time: Time.zone.local(2025, 4, 10, 17, 55))
               sign_in_as(member)

               get dashboard_path

               expect(response.body).to include("Showing 2 attendance records")
               expect(response.body).to include("Mon, Mar 10, 2025 · 5:40 PM",
   "Thu, Apr 10, 2025 · 5:55 PM")
          end

          # T-3.1.3 (rainy): A member with no attendance sees a zero count and the encouraging message.
          it "T-3.1.3 shows a zero count and the empty message when the member has no attendance" do
               record_attendance(other_member, newer_event,
time: Time.zone.local(2025, 4, 10, 17, 45))
               sign_in_as(member)

               get dashboard_path

               expect(response.body).to include("Showing 0 attendance records",
                                                "No attendance recorded yet. Check in at your next event!")
          end
     end

     describe "AC-3.2: I cannot view another member's individual attendance (privacy)" do
          # T-3.2.1 (sunny): Only attendance recorded under the signed-in member is shown.
          it "T-3.2.1 shows only the signed-in member's attendance" do
               own_event = create_event("Ada Meeting", time: Time.zone.local(2025, 3, 10, 18))
               private_event = create_event("Grace Meeting", time: Time.zone.local(2025, 5, 10, 18))
               record_attendance(member, own_event, time: Time.zone.local(2025, 3, 10, 17, 45))
               record_attendance(other_member, private_event,
time: Time.zone.local(2025, 5, 10, 17, 45))
               sign_in_as(member)

               get dashboard_path

               expect(response.body).to include("Showing 1 attendance record", "Ada Meeting")
               expect(response.body).not_to include("Grace Meeting")
          end

          # T-3.2.2 (sunny): Signing in as a different member changes the attendance history shown.
          it "T-3.2.2 updates the attendance history when a different member signs in" do
               ada_event = create_event("Ada Meeting", time: Time.zone.local(2025, 3, 10, 18))
               grace_event = create_event("Grace Meeting", time: Time.zone.local(2025, 4, 10, 18))
               record_attendance(member, ada_event, time: Time.zone.local(2025, 3, 10, 17, 45))
               record_attendance(other_member, grace_event,
time: Time.zone.local(2025, 4, 10, 17, 45))

               sign_in_as(member)
               get dashboard_path
               expect(response.body).to include("Ada Meeting")
               expect(response.body).not_to include("Grace Meeting")

               delete logout_path
               sign_in_as(other_member)
               get dashboard_path
               expect(response.body).to include("Grace Meeting")
               expect(response.body).not_to include("Ada Meeting")
          end
     end

     describe "AC-3.3: I can filter past events by Date & Time" do
          # T-3.3.1 (sunny): Only events inside the date & time range (inclusive) are listed.
          it "T-3.3.1 filters attended events inclusively by date and time" do
               before_range = create_event("Before Range",
time: Time.zone.local(2025, 3, 10, 17, 59))
               in_range = create_event("In Range", time: Time.zone.local(2025, 3, 10, 18))
               after_range = create_event("After Range", time: Time.zone.local(2025, 3, 10, 18, 1))
               [ before_range, in_range, after_range ].each do |event|
                    record_attendance(member, event, time: Time.zone.local(2025, 3, 10, 17, 30))
               end
               sign_in_as(member)

               get dashboard_path,
params: { start_at: "2025-03-10T18:00", end_at: "2025-03-10T18:00" }

               expect(response).to have_http_status(:ok)
               expect(response.body).to include("Showing 1 attendance record", "In Range")
               expect(response.body).not_to include("Before Range", "After Range")
          end

          # T-3.3.2 (rainy): A range that starts and ends in the future shows no events.
          it "T-3.3.2 shows no events for a range entirely in the future" do
               event = create_event("Past Meeting", time: Time.zone.local(2025, 3, 10, 18))
               record_attendance(member, event, time: Time.zone.local(2025, 3, 10, 17, 30))
               sign_in_as(member)

               get dashboard_path,
params: { start_at: "2099-01-01T00:00", end_at: "2099-12-31T23:59" }

               expect(response).to have_http_status(:ok)
               expect(response.body).to include("Showing 0 attendance records",
                                                "No attendance records within this time frame.")
               expect(response.body).not_to include("No attendance recorded yet. Check in at your next event!")
               expect(response.body).not_to include("Past Meeting")
          end

          # T-3.3.3 (sunny, extra edge case): A start-only filter and an end-only filter each apply on their own.
          it "T-3.3.3 applies start-only and end-only time filters" do
               earlier_event = create_event("Earlier Meeting",
time: Time.zone.local(2025, 3, 10, 18))
               later_event = create_event("Later Meeting", time: Time.zone.local(2025, 4, 10, 18))
               [ earlier_event, later_event ].each do |event|
                    record_attendance(member, event, time: event.event_time - 15.minutes)
               end
               sign_in_as(member)

               get dashboard_path, params: { start_at: "2025-04-01T00:00" }
               expect(response.body).to include("Later Meeting")
               expect(response.body).not_to include("Earlier Meeting")

               get dashboard_path, params: { end_at: "2025-03-31T23:59" }
               expect(response.body).to include("Earlier Meeting")
               expect(response.body).not_to include("Later Meeting")
          end

          # T-3.3.4 (rainy, extra edge case): A start time after the end time matches nothing.
          it "T-3.3.4 shows no events when the start is after the end" do
               event = create_event("Past Meeting", time: Time.zone.local(2025, 3, 10, 18))
               record_attendance(member, event, time: Time.zone.local(2025, 3, 10, 17, 30))
               sign_in_as(member)

               get dashboard_path,
params: { start_at: "2025-04-01T00:00", end_at: "2025-03-01T00:00" }

               expect(response).to have_http_status(:ok)
               expect(response.body).to include("Showing 0 attendance records",
                                                "No attendance records within this time frame.")
               expect(response.body).not_to include("Past Meeting")
          end
     end

     describe "AC-3.4: I can click an event in my history to see its information" do
          # T-3.4.1 (sunny): The event link opens a page that displays the event's information.
          it "T-3.4.1 links to a page that displays the event's information" do
               event = create_event("Linked Meeting", time: Time.zone.local(2025, 3, 10, 18))
               record_attendance(member, event, time: Time.zone.local(2025, 3, 10, 17, 45))
               sign_in_as(member)

               get dashboard_path
               expect(response.body).to include(%(<a href="#{event_path(event)}">Linked Meeting</a>))

               get event_path(event)
               expect(response).to have_http_status(:ok)
               expect(response.body).to include("Linked Meeting", "ZACH 102",
"Linked Meeting details")
          end
     end
end
