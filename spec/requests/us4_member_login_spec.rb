require "rails_helper"

# US-4: As an AIChE Member, I want to be able to log into the system with my own account
# so that I can see my personal attendance.
RSpec.describe "US-4 Member login", type: :request do
     let!(:member)       { create_member(email: "sofia@example.com", first_name: "Sofia") }
     let!(:other_member) { create_member(email: "ethan@example.com", first_name: "Ethan") }

     describe "AC-4.1: from the homepage I can access a login page and enter my credentials" do
          # T-US4-1 (sunny): The homepage contains a link to the member login page.
          it "links to the member login page from the homepage" do
               get root_path

               expect(response).to have_http_status(:ok)
               expect(response.body).to include(%(href="#{login_path}"))
          end

          # T-US4-2 (sunny): The login page shows a "Sign in with Google" form that POSTs to OmniAuth
          # with Turbo disabled (required for the redirect to Google to work).
          it "shows a Google sign-in form on the login page" do
               get login_path

               expect(response).to have_http_status(:ok)
               expect(response.body).to include("Log In", "Sign in with Google",
                                                'action="/auth/google_oauth2"', 'method="post"', 'data-turbo="false"')
          end

          # T-US4-3 (rainy): Starting Google sign-in with GET is refused (OmniAuth CSRF protection),
          # so a plain link or image on another site can't start a login.
          it "refuses to start Google sign-in with a GET request" do
               get "/auth/google_oauth2"

               expect(response).to have_http_status(:not_found)
          end

          # T-US4-4 (rainy): A Google account whose email isn't in the members table cannot log in.
          it "rejects a Google account that is not a registered member" do
               sign_in_with_google("stranger@gmail.com")

               expect(response).to redirect_to(root_path)
               expect(flash[:alert]).to include("isn't registered")

               get dashboard_path
               expect(response).to redirect_to(login_path)
          end

          # T-US4-5 (rainy): Cancelling on Google's screen (or any OAuth error) shows a friendly message instead of crashing.
          it "shows an error when Google sign-in is cancelled" do
               OmniAuth.config.mock_auth[:google_oauth2] = :access_denied

               get "/auth/google_oauth2/callback"
               expect(response.location).to include("/auth/failure")

               follow_redirect!
               expect(response).to redirect_to(root_path)
               expect(flash[:alert]).to include("cancelled or failed")
          end
     end

     describe "AC-4.2: after logging in I'm redirected to my member page with my attendance and a list of events" do
          # T-US4-6 (sunny): A member who signs in lands on their personal dashboard with a welcome message.
          it "redirects a member to their dashboard after Google sign-in" do
               get login_path
               sign_in_as(member)

               expect(response).to redirect_to(dashboard_path)
               follow_redirect!
               expect(response.body).to include("Welcome, Sofia", "My attendance",
"Upcoming events")
          end

          # T-US4-7 (sunny): The dashboard lists events the member attended and upcoming events.
          it "lists my attended events and upcoming events" do
               attended = Event.create!(event_name: "Resume Workshop", event_time: 3.days.ago,
                                        event_location: "ZACH 102", event_type: "Professional Development")
               Attendance.create!(member: member, event: attended, role_at_check_in: member.role,
         time_of_check_in: 3.days.ago)
               Event.create!(event_name: "Networking Night", event_time: 1.week.from_now,
         event_type: "Networking")

               sign_in_as(member)
               get dashboard_path

               expect(response.body).to include("My Attendance", "Showing 1 attendance record",
                                                "Resume Workshop", "ZACH 102", "Networking Night")
          end

          # T-US4-8 (sunny): Login matches the email regardless of capitalization, since Google may use a different case than we stored.
          it "logs in regardless of email capitalization" do
               sign_in_with_google("SOFIA@Example.com")

               expect(response).to redirect_to(dashboard_path)
          end

          # T-US4-9 (rainy): A member with no attendance and no upcoming events sees empty-state messages, not a blank page.
          it "shows empty states when there is no attendance or upcoming events" do
               sign_in_as(member)
               get dashboard_path

               expect(response.body).to include("No attendance recorded yet",
         "No upcoming events have been posted")
          end

          # T-US4-10 (rainy): A signed-out visitor cannot open the member page and is sent to the login page.
          it "requires login to view the member dashboard" do
               get dashboard_path

               expect(response).to redirect_to(login_path)
               expect(flash[:alert]).to eq("Please sign in to continue.")
          end

          # T-US4-11 (rainy): If a member's record is deleted after they sign in, their old session stops working.
          it "rejects a session whose member record was deleted" do
               sign_in_as(member)
               member.destroy!

               get dashboard_path
               expect(response).to redirect_to(login_path)
          end

          # T-US4-12 (rainy): A member who opens the admin portal by mistake, then switches to the member login, can still sign in normally.
          it "lets a member sign in after switching from the admin portal to the member login" do
               get admin_login_path
               get login_path
               sign_in_as(member)

               expect(response).to redirect_to(dashboard_path)
          end
     end

     describe "AC-4.3: my login has fewer privileges than an admin and cannot access other members' data" do
          # T-US4-13 (sunny): The dashboard shows only the signed-in member's attendance, never another member's.
          it "shows only my own attendance" do
               mine   = Event.create!(event_name: "My Workshop", event_time: 2.days.ago,
      event_type: "Workshop")
               theirs = Event.create!(event_name: "Their Meeting", event_time: 3.days.ago,
      event_type: "Meeting")
               Attendance.create!(member: member, event: mine, role_at_check_in: member.role,
      time_of_check_in: 2.days.ago)
               Attendance.create!(member: other_member, event: theirs, role_at_check_in: other_member.role,
      time_of_check_in: 3.days.ago)

               sign_in_as(member)
               get dashboard_path

               expect(response.body).to include("My Workshop")
               expect(response.body).not_to include("Their Meeting")
          end

          # T-US4-14 (rainy): Adding another member's id to the URL does not reveal that member's data.
          it "ignores attempts to view another member's dashboard by id" do
               theirs = Event.create!(event_name: "Their Meeting", event_time: 3.days.ago,
      event_type: "Meeting")
               Attendance.create!(member: other_member, event: theirs,
                                  role_at_check_in: other_member.role, time_of_check_in: 3.days.ago)

               sign_in_as(member)
               get dashboard_path, params: { id: other_member.id, member_id: other_member.id }

               expect(response).to have_http_status(:ok)
               expect(response.body).to include("Welcome, Sofia")
               expect(response.body).not_to include("Their Meeting", "Ethan")
          end

          # T-US4-15 (rainy): A signed-in member who types the admin URL is redirected away with an error.
          it "blocks a member from the admin dashboard" do
               sign_in_as(member)
               get admin_dashboard_path

               expect(response).to redirect_to(dashboard_path)
               expect(flash[:alert]).to eq("That page is only available to administrators.")
          end

          # T-US4-16 (sunny): The navigation does not show members a link to the admin area.
          it "hides the admin dashboard link from members" do
               sign_in_as(member)
               get dashboard_path

               expect(response.body).not_to include(%(href="#{admin_dashboard_path}"))
          end
     end
end
