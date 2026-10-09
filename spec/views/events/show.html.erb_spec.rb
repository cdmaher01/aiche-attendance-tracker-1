require 'rails_helper'

RSpec.describe "events/show", type: :view do
  let(:event) { Event.create!(
    event_name:     "Test Event",
    event_time:     DateTime.now + 1.day,
    event_location: "TEST ROOM",
    event_info:     "A test event",
    event_type:     "Social"
  )}

  before do
    assign(:event, event)
    assign(:attendances, [])
  end

  # AC-20.1
  it "AC-20.1: displays the event name" do
    render
    expect(rendered).to include("Test Event")
  end

  # AC-20.1
  it "AC-20.1: displays the date and time label" do
    render
    expect(rendered).to include("Date &amp; Time")
  end

  # AC-20.1
  it "AC-20.1: displays the location" do
    render
    expect(rendered).to include("TEST ROOM")
  end

  # AC-20.1
  it "AC-20.1: displays the event type" do
    render
    expect(rendered).to include("Social")
  end

  # AC-20.1
  it "AC-20.1: displays the description" do
    render
    expect(rendered).to include("A test event")
  end

  context "when current_member is an admin" do
    let(:member) { Member.create!(first_name: "Jane", last_name: "Doe",
                                  email: "jane@tamu.edu", role: "Member") }
    let(:attendance) { Attendance.create!(event: event, member: member,
                                          time_of_check_in: Time.current,
                                          role_at_time_of_check_in: "Member") }

    before do
      assign(:event, event)
      assign(:attendances, [attendance])
      allow(view).to receive(:current_member)
        .and_return(double("Member", admin?: true))
    end

    # AC-20.1
    it "AC-20.1: displays the attendance table" do
      render
      expect(rendered).to include("Attendance")
      expect(rendered).to include("Jane")
      expect(rendered).to include("Doe")
    end

    # AC-20.1
    it "AC-20.1: displays attendance count" do
      render
      expect(rendered).to include("Attendance (1)")
    end

    # AC-20.1
    it "AC-20.1: does not display the attendance table" do
      render
      expect(rendered).not_to include("Attendance")
    end

    # AC-16.2
    it "AC-16.2: displays remove button for each attendee" do
      render
      expect(rendered).to include("Remove")
    end

    # AC-16.2
    it "AC-16.2: displays add attendee form" do
      render
      expect(rendered).to have_selector("form")
    end
  end

  context "when current_member is not an admin" do
    before do
      assign(:event, event)
      assign(:attendances, [])
      allow(view).to receive(:current_member).and_return(nil)
    end
    
    # AC-16.2
    it "AC-16.2: does not display the add attendee form" do
      render
      expect(rendered).not_to have_selector("form")
    end
  end
end