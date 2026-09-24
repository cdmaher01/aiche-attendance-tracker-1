# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
members = [
  {
    first_name: "Jordan",
    last_name: "Kim",
    email: "jordan.kim@example.com",
    role: "President",
    classification: "Senior",
    major: "Chemical Engineering"
  },
  {
    first_name: "Maya",
    last_name: "Patel",
    email: "maya.patel@example.com",
    role: "Officer",
    classification: "Junior",
    major: "Chemical Engineering"
  },
  {
    first_name: "Ethan",
    last_name: "Nguyen",
    email: "ethan.nguyen@example.com",
    role: "Officer",
    classification: "Sophomore",
    major: "Chemical Engineering"
  },
  {
    first_name: "Sofia",
    last_name: "Martinez",
    email: "sofia.martinez@example.com",
    role: "Member",
    classification: "Freshman",
    major: "Chemical Engineering"
  }
].index_by { |attributes| attributes[:email] }

members.each_value do |attributes|
  Member.find_or_create_by!(email: attributes[:email]) do |member|
    member.assign_attributes(attributes)
  end
end

events = [
  {
    event_name: "Fall General Meeting",
    event_location: "MSC 2400",
    event_info: "Semester kickoff meeting with officer introductions and upcoming event announcements.",
    event_time: Time.utc(2026, 10, 1, 18, 0),
    event_type: "General Meeting"
  },
  {
    event_name: "Resume Workshop",
    event_location: "ZACH 102",
    event_info: "Peer review workshop for internship and co-op applications.",
    event_time: Time.utc(2026, 10, 15, 17, 30),
    event_type: "Professional Development"
  },
  {
    event_name: "Industry Networking Night",
    event_location: "Rudder Theatre Complex",
    event_info: "Meet employers and alumni working in chemical engineering roles.",
    event_time: Time.utc(2026, 11, 5, 18, 30),
    event_type: "Networking"
  }
].index_by { |attributes| attributes[:event_name] }

events.each_value do |attributes|
  Event.find_or_create_by!(event_name: attributes[:event_name], event_time: attributes[:event_time]) do |event|
    event.assign_attributes(attributes)
  end
end

officer_assignments = [
  [ "jordan.kim@example.com", "Fall General Meeting" ],
  [ "maya.patel@example.com", "Fall General Meeting" ],
  [ "maya.patel@example.com", "Resume Workshop" ],
  [ "ethan.nguyen@example.com", "Industry Networking Night" ]
]

officer_assignments.each do |email, event_name|
  EventOfficer.find_or_create_by!(
    member: Member.find_by!(email: email),
    event: Event.find_by!(event_name: event_name, event_time: events.fetch(event_name)[:event_time])
  )
end

attendances = [
  [ "jordan.kim@example.com", "Fall General Meeting", Time.utc(2026, 10, 1, 17, 45), "President" ],
  [ "maya.patel@example.com", "Fall General Meeting", Time.utc(2026, 10, 1, 17, 50), "Vice President" ],
  [ "ethan.nguyen@example.com", "Fall General Meeting", Time.utc(2026, 10, 1, 17, 55), "Treasurer" ],
  [ "sofia.martinez@example.com", "Fall General Meeting", Time.utc(2026, 10, 1, 18, 2), "Member" ],
  [ "maya.patel@example.com", "Resume Workshop", Time.utc(2026, 10, 15, 17, 20), "Vice President" ],
  [ "sofia.martinez@example.com", "Resume Workshop", Time.utc(2026, 10, 15, 17, 28), "Member" ],
  [ "ethan.nguyen@example.com", "Industry Networking Night", Time.utc(2026, 11, 5, 18, 15), "Treasurer" ]
]

attendances.each do |email, event_name, check_in_time, role|
  Attendance.find_or_create_by!(
    member: Member.find_by!(email: email),
    event: Event.find_by!(event_name: event_name, event_time: events.fetch(event_name)[:event_time])
  ) do |attendance|
    attendance.time_of_check_in = check_in_time
    attendance.role_at_time_of_check_in = role
  end
end
