require "rails_helper"

RSpec.describe "US-27 Admin member profiles", type: :request do
     let!(:admin) do
          Member.create!(first_name: "Admin", last_name: "User", email: "admin@tamu.edu",
                         role: "Admin")
     end
     let!(:member) do
          Member.create!(
            first_name: "Maya",
            last_name: "Patel",
            email: "maya.patel@tamu.edu",
            role: "Officer",
            major: "CHEN",
            classification: "Junior"
          )
     end

     def html
          Nokogiri::HTML(response.body, nil, "UTF-8")
     end

     describe "AC-27.1: access a profile through the roster" do
          it "T-US27-1 (sunny): links a roster member's name to their profile" do
               sign_in_as(admin)
               get admin_roster_index_path

               row = html.css("table.roster-table tbody tr").find do |item|
                    item["id"] == "member_#{member.id}"
               end
               profile_links = row.css("a").map { |link| link["href"] }

               expect(profile_links).to include(admin_roster_path(member))
               title = row.at_css("a[href='#{admin_roster_path(member)}']")["title"]
               expect(title).to include("Maya Patel")
          end

          it "T-US27-2 (sunny): opens the selected member's profile" do
               sign_in_as(admin)
               get admin_roster_index_path
               get admin_roster_path(member)

               expect(response).to have_http_status(:ok)
               expect(html.at_css("h1").text).to eq("Maya Patel")
          end

          it "T-US27-3 (rainy): returns not found for an unknown member" do
               sign_in_as(admin)

               get admin_roster_path(id: 0)

               expect(response).to have_http_status(:not_found)
          end

          it "T-US27-4 (rainy): prevents a non-admin from opening a member profile" do
               sign_in_as(member)

               get admin_roster_path(member)

               expect(response).to redirect_to(dashboard_path)
          end

          it "T-US27-5 (rainy): redirects a guest away from a member profile" do
               get admin_roster_path(member)

               expect(response).to redirect_to(login_path)
          end
     end

     describe "AC-27.2: view information associated with a member" do
          before { sign_in_as(admin) }

          it "T-US27-6 (sunny): displays contact and academic details and member attendance" do
               event = Event.create!(
                 event_name: "Fall General Meeting",
                 event_time: Time.zone.local(2026, 9, 10, 18, 0),
                 event_type: "General Meeting"
               )
               Attendance.create!(
                 member:,
                 event:,
                 role_at_check_in: member.role,
                 time_of_check_in: Time.zone.local(2026, 9, 10, 18, 5)
               )

               get admin_roster_path(member)

               expect(response).to have_http_status(:ok)
               profile_details = html.css(".member-details").text
               expect(profile_details).to include(
                 "maya.patel@tamu.edu", "Officer", "CHEN", "Junior"
               )
               expect(html.at_css("#attendance-count").text.strip).to eq("1")
               expect(html.css("table.attendance-table tbody tr").first.text).to include(
                 "Fall General Meeting", "Officer"
               )
          end

          it "T-US27-7 (rainy): explains missing optional profile and attendance information" do
               member.update!(major: nil, classification: nil)

               get admin_roster_path(member)

               expect(response).to have_http_status(:ok)
               expect(html.css(".member-details dd").map(&:text)).to include("—")
               expect(html.at_css("#attendance-count").text.strip).to eq("0")
               empty_state = html.at_css("#no-attendance").text
               expect(empty_state).to include("No attendance recorded yet")
          end
     end
end
