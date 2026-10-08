require "rails_helper"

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

  it "shows only the signed-in member's attendance in newest-first order" do
    older_event = create_event("Older Meeting", time: Time.zone.local(2025, 3, 10, 18))
    newer_event = create_event("Newer Meeting", time: Time.zone.local(2025, 4, 10, 18))
    private_event = create_event("Grace's Meeting", time: Time.zone.local(2025, 5, 10, 18))
    record_attendance(member, older_event, time: Time.zone.local(2025, 3, 10, 17, 45))
    record_attendance(member, newer_event, time: Time.zone.local(2025, 4, 10, 17, 45))
    record_attendance(other_member, private_event, time: Time.zone.local(2025, 5, 10, 17, 45))
    sign_in_as(member)

    get dashboard_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("My Attendance", "Showing 2 attendance records",
                                     "Newer Meeting", "Older Meeting")
    expect(response.body).to include("Thu, Apr 10, 2025 · 6:00 PM",
                                     "Thu, Apr 10, 2025 · 5:45 PM",
                                     "ZACH 102")
    expect(response.body).not_to include("Grace's Meeting")
    expect(response.body.index("Newer Meeting")).to be < response.body.index("Older Meeting")
  end

  it "updates the attendance history when a different member signs in" do
    ada_event = create_event("Ada Meeting", time: Time.zone.local(2025, 3, 10, 18))
    grace_event = create_event("Grace Meeting", time: Time.zone.local(2025, 4, 10, 18))
    record_attendance(member, ada_event, time: Time.zone.local(2025, 3, 10, 17, 45))
    record_attendance(other_member, grace_event, time: Time.zone.local(2025, 4, 10, 17, 45))

    sign_in_as(member)
    get dashboard_path
    expect(response.body).to include("Ada Meeting")
    expect(response.body).not_to include("Grace Meeting")

    sign_in_as(other_member)
    get dashboard_path
    expect(response.body).to include("Grace Meeting")
    expect(response.body).not_to include("Ada Meeting")
  end

  it "filters attended events inclusively by date and time" do
    before_range = create_event("Before Range", time: Time.zone.local(2025, 3, 10, 17, 59))
    in_range = create_event("In Range", time: Time.zone.local(2025, 3, 10, 18))
    after_range = create_event("After Range", time: Time.zone.local(2025, 3, 10, 18, 1))
    [ before_range, in_range, after_range ].each do |event|
      record_attendance(member, event, time: Time.zone.local(2025, 3, 10, 17, 30))
    end
    sign_in_as(member)

    get dashboard_path, params: { start_at: "2025-03-10T18:00", end_at: "2025-03-10T18:00" }

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Showing 1 attendance record", "In Range")
    expect(response.body).not_to include("Before Range", "After Range")
  end

  it "shows no events for a date and time range entirely in the future" do
    event = create_event("Past Meeting", time: Time.zone.local(2025, 3, 10, 18))
    record_attendance(member, event, time: Time.zone.local(2025, 3, 10, 17, 30))
    sign_in_as(member)

    get dashboard_path, params: { start_at: "2099-01-01T00:00", end_at: "2099-12-31T23:59" }

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Showing 0 attendance records",
                                     "No attendance records within this time frame.")
    expect(response.body).not_to include("No attendance recorded yet. Check in at your next event!")
    expect(response.body).not_to include("Past Meeting")
  end

  it "applies start-only and end-only time filters" do
    earlier_event = create_event("Earlier Meeting", time: Time.zone.local(2025, 3, 10, 18))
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

  it "shows the filter-specific empty message when the start is after the end" do
    event = create_event("Past Meeting", time: Time.zone.local(2025, 3, 10, 18))
    record_attendance(member, event, time: Time.zone.local(2025, 3, 10, 17, 30))
    sign_in_as(member)

    get dashboard_path, params: { start_at: "2025-04-01T00:00", end_at: "2025-03-01T00:00" }

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Showing 0 attendance records",
                                     "No attendance records within this time frame.")
    expect(response.body).not_to include("Past Meeting")
  end
end
