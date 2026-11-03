require "rails_helper"

# US-2: As an AIChE Member, I want to see events in a scrolling table
# so that I am certain not to miss out on any events.
RSpec.describe "US-2 Scrolling events table", type: :request do
     let!(:member) { create_member(email: "sofia@example.com", first_name: "Sofia") }

     before { sign_in_as(member) }

     def create_event(name, **attributes)
          Event.create!(event_name: name, event_time: 1.week.from_now, event_type: "General Meeting",
   **attributes)
     end

     describe "AC-2.1: user can view all events without scrolling through an extremely long webpage" do
          # T-US2-1 (sunny): Events are shown in a table inside a scrolling box, reachable from the header.
          it "shows events in a scrolling table" do
               create_event("Resume Workshop")
               get events_path

               expect(response.body).to include('class="table-scroll"', '<table class="events-table">',
                                                %(<a href="#{events_path}">Events</a>))
          end

          # T-US2-2 (rainy): Even with 45 events the page only renders 20 rows.
          it "never renders more than 20 rows" do
               45.times { |i| create_event("Event #{i}") }
               get events_path

               expect(response.body.scan('<tr id="event_').size).to eq(20)
          end
     end

     describe "AC-2.2: events are sorted by date added, newest first" do
          before do
               create_event("Added first", created_at: 2.days.ago)
               create_event("Added last",  created_at: 1.hour.ago)
          end

          # T-US2-3 (sunny): The most recently added event is listed first.
          it "lists the newest event first" do
               get events_path

               expect(response.body.index("Added last")).to be < response.body.index("Added first")
          end

          # T-US2-4 (rainy): An unknown sort value falls back to newest first instead of erroring.
          it "falls back to newest first for an unknown sort" do
               get events_path(sort: "hacked")

               expect(response).to have_http_status(:ok)
               expect(response.body.index("Added last")).to be < response.body.index("Added first")
          end
     end

     describe "AC-2.3: all events added by an officer are displayed accurately" do
          # T-US2-5 (sunny): All 25 events appear across the two pages, including past events.
          it "shows every event across the pages" do
               create_event("Last month's meeting", event_time: 1.month.ago)
               24.times { |i| create_event("Event #{i}") }

               get events_path
               first_page = response.body.scan('<tr id="event_').size
               get events_path(page: 2)

               expect(first_page + response.body.scan('<tr id="event_').size).to eq(25)
               expect(response.body).to include("Last month&#39;s meeting")
          end

          # T-US2-6 (rainy): HTML typed into an event is shown as text, never run as code.
          it "escapes HTML in event fields" do
               create_event("Social", event_info: "<script>alert('x')</script>")
               get events_path

               expect(response.body).not_to include("<script>alert('x')</script>")
          end
     end

     describe "AC-2.4: complete description of each event including Date & Time, Event, Location, and Description" do
          # T-US2-7 (sunny): Date & Time, Event, Location, and Description are all shown for an event.
          it "shows the event's details" do
               create_event("Networking Night", event_time: Time.zone.local(2026, 11, 5, 18, 30),
                                                event_location: "Rudder Theatre", event_info: "Meet employers.")
               get events_path

               expect(response.body).to include("Thu, Nov 5, 2026 · 6:30 PM", "Networking Night",
      "Rudder Theatre", "Meet employers.")
          end

          # T-US2-8 (rainy): A very long description is shown in full, not cut off.
          it "shows a long description in full" do
               long_description = "Tour the plant and meet the engineers. " * 20
               create_event("Plant Tour", event_info: long_description.strip)
               get events_path

               expect(response.body).to include(long_description.strip)
          end
     end
end
