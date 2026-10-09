require 'rails_helper'

RSpec.describe "events/show", type: :view do
  let(:event) { Event.create!(
    event_name:     "Test Event",
    event_time:     DateTime.now + 1.day,
    event_location: "TEST ROOM",
    event_info:     "A test event",
    event_type:     "Social"
  )}
  let(:member) { Member.create!(first_name: "Jane", last_name: "Doe",
                                email: "jane@tamu.edu", role: "Member") }
  let(:attendance) { Attendance.create!(event: event, member: member,
                                        time_of_check_in: Time.current,
                                        role_at_time_of_check_in: "Member") }

  before do
    assign(:event, event)
    assign(:attendances, [])
    view.define_singleton_method(:current_member) { nil }
  end

  # AC-20.1
  it "T-20.1: displays the event name" do
    render
    expect(rendered).to include("Test Event")
  end

  # AC-20.1
  it "T-20.1: displays the date and time label" do
    render
    expect(rendered).to include("Date & Time")
  end

  # AC-20.1
  it "T-20.1: displays the location" do
    render
    expect(rendered).to include("TEST ROOM")
  end

  # AC-20.1
  it "T-20.1: displays the event type" do
    render
    expect(rendered).to include("Social")
  end

  # AC-20.1
  it "T-20.1: displays the description" do
    render
    expect(rendered).to include("A test event")
  end

  context "when current_member is an admin" do
    before do
      assign(:event, event)
      assign(:attendances, [ attendance ])
      admin = double("Member", admin?: true)
      view.define_singleton_method(:current_member) { admin }
    end

    # AC-20.1
    it "T-20.1: displays the attendance table" do
      render
      expect(rendered).to include("Attendance")
      expect(rendered).to include("Jane")
      expect(rendered).to include("Doe")
    end

    # AC-20.1
    it "T-20.1: displays attendance count" do
      render
      expect(rendered).to include("Attendance (1)")
    end

    # AC-16.1
    it "T-16.1: displays remove button for each attendee" do
      render
      expect(rendered).to include("Remove")
    end

    # AC-16.1
    it "T-16.1: displays add attendee form" do
      render
      expect(rendered).to have_selector("form")
    end
  end

  context "when current_member is not an admin" do
    before do
      assign(:event, event)
      assign(:attendances, [ attendance ])
      view.define_singleton_method(:current_member) { nil }
    end

    it "does not display attendance or attendee controls" do
      render
      expect(rendered).not_to include("Attendance", "Jane", "Doe")
      expect(rendered).not_to have_selector("form")
    end
  end
end
