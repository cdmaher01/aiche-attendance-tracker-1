require 'rails_helper'

RSpec.describe "Attendances", type: :request do
     before { host! "localhost" }
     let(:admin)  { Member.create!(first_name: "Admin", last_name: "User",
                                   email: "admin@tamu.edu", role: "Admin") }
     let(:member) { Member.create!(first_name: "Jane", last_name: "Doe",
                                   email: "jane@tamu.edu", role: "Member",
                                   classification: "Junior", major: "CHEN") }
     let(:event)  { Event.create!(event_name: "Test Event",
                                  event_time: DateTime.now + 1.day,
                                  event_type: "Social") }
     let(:attendance) do
          Attendance.create!(event: event, member: member,
                             time_of_check_in: Time.current,
                             role_at_time_of_check_in: "Member")
     end

     before { sign_in_as(admin) }

     describe "POST /events/:event_id/attendances" do
          # AC-16.1
          it "T-16.1: adds existing member to attendance" do
               expect {
                    post event_attendances_path(event), params: { email: member.email }
               }.to change(Attendance, :count).by(1)
               expect(response).to redirect_to(event_path(event))
          end

          # AC-16.1
          it "T-16.1: does not add duplicate attendance for same member and event" do
               Attendance.create!(event: event, member: member,
                                  time_of_check_in: Time.current,
                                  role_at_time_of_check_in: "Member")
               expect {
                    post event_attendances_path(event), params: { email: member.email }
               }.not_to change(Attendance, :count)
          end

          # AC-16.2
          it "T-16.2: attendance immediately updates after being added" do
               post event_attendances_path(event), params: { email: member.email }
               expect(event.attendances.count).to eq(1)
          end

          # AC-16.3 / AC-11.2
          it "T-16.3/T-11.2: creates a new member profile when no match found" do
               expect {
                    post event_attendances_path(event), params: {
                      email:          "new@tamu.edu",
                      first_name:     "New",
                      last_name:      "Member",
                      classification: "Sophomore",
                      major:          "MEEN"
                    }
               }.to change(Member, :count).by(1).and change(Attendance, :count).by(1)
          end
     end

     describe "DELETE /attendances/:id" do
          it "T-16.1: allows an admin to remove an attendee for an event" do
               attendance

               expect {
                    delete attendance_path(attendance)
               }.to change(Attendance, :count).by(-1)

               expect(response).to redirect_to(event_path(event))
               expect(flash[:notice]).to eq("Attendee removed successfully.")
          end

          it "T-16.1: does not allow a non-admin to remove an attendee" do
               attendance
               sign_in_as(member)

               expect {
                    delete attendance_path(attendance)
               }.not_to change(Attendance, :count)

               expect(response).to redirect_to(dashboard_path)
               expect(flash[:alert]).to eq("That page is only available to administrators.")
          end
     end
end
