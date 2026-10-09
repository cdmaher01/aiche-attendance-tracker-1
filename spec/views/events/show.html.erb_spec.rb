require 'rails_helper'

RSpec.describe "events/show", type: :view do
     let(:event) { Event.create!(
       event_name: "Test Event",
       event_time: DateTime.now + 1.day,
       event_location: "TEST ROOM",
       event_info: "A test event",
       event_type: "Social"
     )}

     before do
          assign(:event, event)
          assign(:attendances, [])  # add this
     end

     it "displays the event name" do
          render
          expect(rendered).to include("Test Event")
     end

     it "displays the date and time" do
          render
          expect(rendered).to include("Date & Time")
     end

     it "displays the location" do
          render
          expect(rendered).to include("TEST ROOM")
     end

     it "displays the event type" do
          render
          expect(rendered).to include("Social")
     end

     it "displays the description" do
          render
          expect(rendered).to include("A test event")
     end

     xcontext "when current_user is an admin" do
          pending "needs to merge with OAuth"
          let(:member) { Member.create!(first_name: "Jane", last_name: "Doe",
                                        email: "jane@example.com") }
          let(:attendance) { Attendance.create!(event: event, member: member,
                                                time_of_check_in: Time.current,
                                                role_at_time_of_check_in: "member") }

          before do
               assign(:event, event)
               assign(:attendances, [ attendance ])
               allow(view).to receive(:current_user).and_return(double(admin?: true))
          end

          it "displays the attendance table" do
               pending "needs to merge with OAuth"
               render
               expect(rendered).to include("Attendance")
               expect(rendered).to include("Jane")
               expect(rendered).to include("Doe")
          end
     end

     xcontext "when current_user is not an admin" do
          pending "needs to merge with OAuth"
          before do
               assign(:event, event)
               assign(:attendances, [])
               allow(view).to receive(:current_user).and_return(nil)
          end

          it "does not display the attendance table" do
               pending "needs to merge with OAuth"
               render
               expect(rendered).not_to include("Attendance")
          end
     end
end
