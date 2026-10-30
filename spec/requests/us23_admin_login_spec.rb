require "rails_helper"

# US-23: As an Administrator, I want to be able to log into the system,
# so that the system will be protected.
#
# Design: members and administrators share one Google login (/login). The app sends
# admin roles (Member::ADMIN_ROLES) to the admin dashboard and everyone else to the member dashboard.
RSpec.describe "US-23 Administrator login", type: :request do
     let!(:admin)   {
 create_member(email: "jordan@example.com", first_name: "Jordan", role: "President") }
     let!(:officer) {
    create_member(email: "maya@example.com",   first_name: "Maya",   role: "Officer") }

     describe "AC-23.1: from the homepage I can access the login portal" do
          # T-US23-1 (sunny): The homepage has a single login button shared by members and administrators (no separate admin login link).
          it "links to the shared login page from the homepage, with no separate admin login" do
               get root_path

               expect(response.body).to include(%(href="#{login_path}"), "Log in")
               expect(response.body).not_to include(%(href="#{admin_login_path}"))
          end

          # T-US23-2 (sunny): The shared login page offers Google sign-in and tells administrators they'll be taken to the admin view.
          it "tells administrators the shared login takes them to the admin dashboard" do
               get login_path

               expect(response).to have_http_status(:ok)
               expect(response.body).to include("Sign in with Google",
         "taken to the admin dashboard automatically")
          end

          # T-US23-3 (rainy): An admin who is already signed in and opens the login page again goes straight to the admin page.
          it "skips the login page for an admin who is already signed in" do
               sign_in_as(admin)
               get login_path

               expect(response).to redirect_to(admin_dashboard_path)
          end
     end

     describe "AC-23.2: I enter unique credentials and, as an admin, am redirected to an admin page" do
          # T-US23-4 (sunny): A President who signs in on the login page is redirected to the admin dashboard.
          it "redirects a President to the admin dashboard" do
               get login_path
               sign_in_as(admin)

               expect(response).to redirect_to(admin_dashboard_path)
               follow_redirect!
               expect(response).to have_http_status(:ok)
               expect(response.body).to include("Admin dashboard", "Welcome, Jordan!")
          end

          # T-US23-5 (sunny): Every role in Member::ADMIN_ROLES (e.g. "Admin") is sent to the admin dashboard.
          it "redirects an Admin-role member to the admin dashboard" do
               chair = create_member(email: "chair@example.com", role: "Admin")

               get login_path
               sign_in_as(chair)

               expect(response).to redirect_to(admin_dashboard_path)
          end

          # T-US23-6: Officers have admin access but cannot access President-only privileges.
          it "sends an Officer to the admin dashboard and blocks the privileges page" do
               get login_path
               sign_in_as(officer)

               expect(response).to redirect_to(admin_dashboard_path)
               get admin_dashboard_path
               expect(response).to have_http_status(:ok)

               get admin_privileges_path
               expect(response).to redirect_to(dashboard_path)
               expect(flash[:alert]).to eq("That page is only available to the President.")
          end

          # T-US23-7 (rainy): A regular Member who signs in gets the member view and cannot open the admin dashboard.
          it "sends a regular member to the member dashboard and blocks the admin dashboard" do
               member = create_member(email: "sofia@example.com", role: "Member")

               get login_path
               sign_in_as(member)

               expect(response).to redirect_to(dashboard_path)
               get admin_dashboard_path
               expect(response).to redirect_to(dashboard_path)
          end

          # T-US23-8 (rainy): An unregistered Google account is rejected.
          it "rejects an unregistered Google account" do
               get login_path
               sign_in_with_google("intruder@gmail.com")

               expect(response).to redirect_to(root_path)
               expect(flash[:alert]).to include("isn't registered")
          end

          # T-US23-9 (rainy): A signed-out visitor who opens the admin page directly is sent to login.
          it "requires login to view the admin dashboard" do
               get admin_dashboard_path

               expect(response).to redirect_to(login_path)
          end
     end

     describe "Direct /admin/login URL (no longer linked from the UI, still handled by SessionsController)" do
          # T-US23-10 (sunny): An admin who opens /admin/login directly can still sign in and reach the admin dashboard.
          it "signs an admin in from the direct admin login URL" do
               get admin_login_path
               sign_in_as(admin)

               expect(response).to redirect_to(admin_dashboard_path)
          end

          # T-US23-11 (rainy): A non-admin who opens /admin/login directly is refused, sent to the homepage, and NOT logged in.
          it "refuses a non-admin at the direct admin login URL without logging them in" do
               get admin_login_path
               member = create_member(email: "non-admin@example.com", role: "Member")
               sign_in_as(member)

               expect(response).to redirect_to(root_path)
               expect(flash[:alert]).to eq("That account doesn't have administrator access. Please use the member login instead.")
               get dashboard_path
               expect(response).to redirect_to(login_path)
          end
     end

     describe "AC-23.3: from the admin page I can manage events and add members/officers" do
          before { sign_in_as(admin) }

          # T-US23-12 (sunny): The admin dashboard provides entry points for events and member management.
          it "shows the Manage events and Manage members links" do
               get admin_dashboard_path

               expect(response).to have_http_status(:ok)
               expect(response.body).to include(%(href="#{admin_events_path}"), "Manage events",
         %(href="#{admin_roster_index_path}"), "Manage members")
          end

          # T-US23-13 (sunny): Member management is available from the roster page.
          it "provides an Add New Member action on the roster" do
               get admin_roster_index_path

               expect(response).to have_http_status(:ok)
               expect(response.body).to include(%(href="#{new_admin_member_path}"), "Add New Member")
          end

          # T-US23-14 (sunny): The admin's navigation links to both the admin dashboard and their own attendance page.
          it "shows admin navigation links" do
               get admin_dashboard_path

               expect(response.body).to include(%(href="#{admin_dashboard_path}"),
         %(href="#{dashboard_path}"))
          end
     end
end
