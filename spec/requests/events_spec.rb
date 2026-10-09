require 'rails_helper'

RSpec.describe "Events", type: :request do
  describe "GET /events/:id" do
    let(:event) { Event.create!(
      event_name:     "Test Event",
      event_time:     DateTime.now + 1.day,
      event_location: "TEST ROOM",
      event_info:     "A test event",
      event_type:     "Social"
    )}

    # AC-20.1
    it "AC-20.1: returns http success for a valid event" do
      get "/events/#{event.id}"
      expect(response).to have_http_status(:success)
    end

    # AC-20.1
    it "AC-20.1: displays the event name" do
      get "/events/#{event.id}"
      expect(response.body).to include("Test Event")
    end

    # AC-20.1
    it "AC-20.1: displays the event time" do
      get "/events/#{event.id}"
      expect(response.body).to include("Date &amp; Time")
    end

    # AC-20.1
    it "AC-20.1: displays the event location" do
      get "/events/#{event.id}"
      expect(response.body).to include("TEST ROOM")
    end

    # AC-20.1
    it "AC-20.1: displays the event type" do
      get "/events/#{event.id}"
      expect(response.body).to include("Social")
    end

    # AC-20.1
    it "AC-20.1: displays the event description" do
      get "/events/#{event.id}"
      expect(response.body).to include("A test event")
    end

    it "returns 404 for a nonexistent event" do
      get "/events/-1"
      expect(response).to have_http_status(:not_found)
    end

    context "when admin is logged in" do
      before { sign_in_as(admin) }

      it "AC-20.1: displays attendance table when admin is logged in" do
        get "/events/#{event.id}"
        expect(response.body).to include("Attendance")
      end
    end

    context "when not logged in" do
      it "AC-20.1: hides attendance table when not logged in" do
        get "/events/#{event.id}"
        expect(response.body).not_to include("Attendance")
      end
    end
  end
end