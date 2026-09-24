require "rails_helper"

RSpec.describe "Core models" do
  let(:event) { Event.create!(event_name: "General Meeting", event_time: Time.current) }
  let(:member) do
    Member.create!(first_name: "Ada", last_name: "Lovelace", email: "ada@example.com")
  end

  # T-database_setup-1: Empty member and event records should fail validation because their required fields are missing.
  it "requires the fields mandated for members and events" do
    expect(Member.new).not_to be_valid
    expect(Event.new).not_to be_valid
  end

  # T-database_setup-2: A second member using an existing email should be invalid and report an email uniqueness error.
  it "enforces unique member email addresses" do
    member

    duplicate = Member.new(first_name: "Ada", last_name: "Byron", email: member.email)

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:email]).to include("has already been taken")
  end

  # T-database_setup-3: A saved check-in should persist and be reachable through both member and event associations.
  it "associates check-ins with members and events" do
    attendance = Attendance.create!(event: event, member: member, time_of_check_in: Time.current)

    expect(member.attended_events).to contain_exactly(event)
    expect(event.attendees).to contain_exactly(member)
    expect(attendance).to be_persisted
  end

  # T-database_setup-4: A check-in requires a timestamp.
  it "requires a check-in timestamp" do
    attendance = Attendance.new(event: event, member: member)

    expect(attendance).not_to be_valid
    expect(attendance.errors[:time_of_check_in]).to include("can't be blank")
  end

  # T-database_setup-5: A duplicate check-in for the same member and event should be invalid with a member uniqueness error.
  it "allows only one attendance per member and event" do
    Attendance.create!(event: event, member: member, time_of_check_in: Time.current)
    duplicate = Attendance.new(event: event, member: member, time_of_check_in: Time.current)

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:member_id]).to include("has already been taken")
  end

  # T-database_setup-6: An officer assignment should make the event reachable from the member and the member reachable from the event.
  it "associates event officers with members and events" do
    EventOfficer.create!(event: event, member: member)

    expect(member.officer_events).to contain_exactly(event)
    expect(event.officers).to contain_exactly(member)
  end
end
