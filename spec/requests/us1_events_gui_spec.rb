require "rails_helper"

# US-1: As a user, I want to view the event information using a graphical user interface,
# so I can easily find information regarding an event.
RSpec.describe "US-1 Events graphical interface", type: :request do
     let!(:member) { create_member(email: "sofia@example.com", first_name: "Sofia") }

     def create_event(name, **attributes)
          Event.create!(event_name: name, event_time: 1.week.from_now, event_type: "General Meeting",
   **attributes)
     end

     describe "AC-1.1: application shows AIChE logo on Events page" do
          # T-US1-1 (sunny): A signed-in member sees the AIChE logo on the Events page.
          it "shows the AIChE logo" do
               sign_in_as(member)
               get events_path

               expect(response).to have_http_status(:ok)
               expect(response.body).to include('alt="AIChE logo"')
          end

          # T-US1-2 (rainy): A signed-out visitor is sent to the login page.
          it "requires login" do
               get events_path

               expect(response).to redirect_to(login_path)
          end
     end

     describe "AC-1.2: date/time, location, and description are clearly marked and seen first" do
          before { sign_in_as(member) }

          # T-US1-3 (sunny): Date & Time, Location, and Description are the first columns and show the event's values.
          it "shows date/time, location, and description first" do
               create_event("Resume Workshop", event_time: Time.zone.local(2026, 10, 15, 17, 30),
                                               event_location: "ZACH 102", event_info: "Peer resume review.")
               get events_path

               expect(response.body).to match(/Date &amp; Time.*Location.*Description.*Event/m)
               expect(response.body).to include("Thu, Oct 15, 2026 · 5:30 PM", "ZACH 102",
         "Peer resume review.")
          end

          # T-US1-4 (rainy): An event with no location or description shows a dash instead of an empty cell.
          it "shows a dash for missing fields" do
               create_event("Mystery Event")
               get events_path

               expect(response.body).to include("<td class=\"events-table__key\">—</td>")
          end
     end

     describe "AC-1.3: able to show 20 events at a time" do
          before do
               25.times { |i| create_event("Event #{i}") }
               sign_in_as(member)
          end

          # T-US1-5 (sunny): Page 1 shows 20 events and page 2 shows the other 5.
          it "shows 20 events per page" do
               get events_path
               expect(response.body.scan('<tr id="event_').size).to eq(20)
               expect(response.body).to include("Showing 20 of 25 events")

               get events_path(page: 2)
               expect(response.body.scan('<tr id="event_').size).to eq(5)
          end

          # T-US1-6 (rainy): Invalid page numbers show a real page instead of an error.
          it "handles invalid page numbers" do
               get events_path(page: "abc")
               expect(response.body).to include("Page 1 of 2")

               get events_path(page: 999)
               expect(response.body).to include("Page 2 of 2")
          end
     end

     describe "AC-1.4: able to organize events by date, type, and officer in charge" do
          let!(:officer) {
    create_member(email: "maya@example.com", first_name: "Maya", last_name: "Patel",
role: "Officer") }

          before do
               create_event("Networking Night", event_time: 3.days.from_now,
event_type: "Networking")
               workshop = create_event("Resume Workshop", event_time: 1.day.from_now,
         event_type: "Professional Development")
               EventOfficer.create!(member: officer, event: workshop)
               sign_in_as(member)
          end

          # T-US1-7 (sunny): Sorting by event date lists the soonest event first.
          it "sorts by event date" do
               get events_path(sort: "date")

               expect(response.body.index("Resume Workshop")).to be < response.body.index("Networking Night")
          end

          # T-US1-8 (sunny): Sorting by type lists events alphabetically by type.
          it "sorts by type" do
               get events_path(sort: "type")

               expect(response.body.index("Networking Night")).to be < response.body.index("Resume Workshop")
          end

          # T-US1-9 (sunny): Filtering by type or officer shows only the matching events.
          it "filters by type and by officer in charge" do
               get events_path(type: "Networking")
               expect(response.body).to include("Networking Night")
               expect(response.body).not_to include(">Resume Workshop</a>")

               get events_path(officer_id: officer.id)
               expect(response.body).to include("Resume Workshop", "Maya Patel")
               expect(response.body).not_to include(">Networking Night</a>")
          end

          # T-US1-10 (rainy): Filters that match nothing show a helpful message.
          it "explains when no events match" do
               get events_path(type: "Banquet")

               expect(response.body).to include("No events match these filters.")
          end
     end
end
