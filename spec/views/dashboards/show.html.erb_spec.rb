require "rails_helper"

RSpec.describe "dashboards/show", type: :view do
  let(:member) { Member.create!(first_name: "Ada", last_name: "Lovelace",
                                email: "ada@example.com", role: "Member") }
  let(:event_type) { EventType.find_or_create_by!(event_type: "General Meeting") }
  let(:older_event) do
    Event.create!(event_name: "Older Event",
                  event_time: Time.zone.parse("2025-03-10 18:00"),
                  event_location: "Room 101",
                  event_info: "An older event",
                  event_type:)
  end
  let(:newer_event) do
    Event.create!(event_name: "Newer Event",
                  event_time: Time.zone.parse("2025-04-10 18:00"),
                  event_location: "Room 202",
                  event_info: "A newer event",
                  event_type:)
  end
  let(:check_in_time) { Time.zone.parse("2025-04-10 17:45") }

     before do
          Attendance.create!(event: older_event, member:, time_of_check_in: check_in_time - 1.month,
                             role_at_time_of_check_in: "Member")
          Attendance.create!(event: newer_event, member:, time_of_check_in: check_in_time,
                             role_at_time_of_check_in: "Member")
          assign(:member, member)
          assign(:attended_events, [ newer_event, older_event ])
          assign(:attendances_by_event_id, member.attendances.index_by(&:event_id))
          assign(:upcoming_events, [])
     end

     it "displays attendance count and event details in the specified columns" do
          render

          expect(rendered).to include("My Attendance", "Showing 2 attendance records")
          expect(rendered).to include("Event", "Date &amp; Time", "Location", "Check in Time")
          expect(rendered).to include("Newer Event", "Room 202", "Older Event", "Room 101")
          expect(rendered).to include(newer_event.event_time.strftime("%a, %b %-d, %Y · %-I:%M %p"))
          expect(rendered).to include(older_event.event_time.strftime("%a, %b %-d, %Y · %-I:%M %p"))
          expect(rendered).to include(check_in_time.strftime("%a, %b %-d, %Y · %-I:%M %p"))
     end

     it "shows the newest attended event before older events" do
          render

          expect(rendered.index("Newer Event")).to be < rendered.index("Older Event")
     end

     it "links each attended event to its event details page" do
          render

          expect(rendered).to have_link("Newer Event", href: event_path(newer_event))
          expect(rendered).to have_link("Older Event", href: event_path(older_event))
     end

  it "provides date-only range filters and help text" do
    render

    expect(rendered).to include("Filter Events:", "Occurring After", "Occurring Before")
    expect(rendered).to have_field("start_at", type: "date")
    expect(rendered).to have_field("end_at", type: "date")
    expect(rendered).not_to have_css('input[type="datetime-local"]')
    expect(rendered).to have_css('[role="tooltip"]',
                                 text: "Set an after date to find events occurring " \
                                       "on or after that date")
    expect(rendered).to have_button("Apply", class: "button button--small")
    expect(rendered).to have_link("Clear", href: dashboard_path)
  end

     # T-3.4.2 (rainy): An event without an event page is listed without a link.
     it "T-3.4.2 does not link an event that has no event page" do
          unsaved_event = Event.new(event_name: "Pageless Event", event_time: Time.zone.parse("2025-05-10 18:00"),
                                    event_location: "Room 303", event_type:)
          attendance = Attendance.new(time_of_check_in: check_in_time)
          assign(:attended_events, [ unsaved_event ])
          assign(:attendances_by_event_id, { nil => attendance })

          render

          expect(rendered).to include("Pageless Event")
          expect(rendered).not_to have_link("Pageless Event")
     end

     context "when the member has no attendance" do
          before { assign(:attended_events, Event.none) }

          it "shows an empty attendance message and a zero count" do
               render

               expect(rendered).to include("My Attendance", "Showing 0 attendance records")
               expect(rendered).to include("No attendance recorded yet. Check in at your next event!")
          end

    it "shows a filter-specific message when a date range is active" do
      assign(:start_at, "2025-05-01")

               render

               expect(rendered).to include("No attendance records within this time frame.")
               expect(rendered).not_to include("No attendance recorded yet. Check in at your next event!")
          end
     end
end
