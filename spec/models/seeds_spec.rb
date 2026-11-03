require "rails_helper"

RSpec.describe "Seed data" do
     it "creates the expected records and is idempotent" do
          Rails.application.load_seed

          expect(Member.count).to eq(4)
          expect(Event.count).to eq(3)
          expect(EventOfficer.count).to eq(4)
          expect(Attendance.count).to eq(7)
          expect(Member.find_by!(email: "jordan.kim@example.com").officer_events).to include(
            Event.find_by!(event_name: "Fall General Meeting")
          )

          record_counts = [ Member.count, Event.count, EventOfficer.count, Attendance.count ]

          Rails.application.load_seed

          expect([ Member.count, Event.count, EventOfficer.count,
   Attendance.count ]).to eq(record_counts)
     end
end
