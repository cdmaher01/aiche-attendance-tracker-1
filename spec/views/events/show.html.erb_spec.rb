require 'rails_helper'

RSpec.describe "events/show", type: :view do
  let(:event) { Event.create!(
    event_name: "Test Event",
    event_time: DateTime.now + 1.day,
    event_location: "TEST ROOM",
    event_info: "A test event",
    event_type: "Social"
  )}

  before { assign(:event, event) }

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
end