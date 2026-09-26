require "rails_helper"

# US-23: As an Administrator, I want to be able to log into the system,
# so that the system will be protected.
RSpec.describe "US-23 Administrator login", type: :request do
  let!(:admin)   { create_member(email: "jordan@example.com", first_name: "Jordan", role: "President") }
  let!(:officer) { create_member(email: "maya@example.com",   first_name: "Maya",   role: "Officer") }

  describe "AC-23.1: from the homepage I can access the administrator login portal" do
    # T-US23-1 (sunny): The homepage contains a link to the administrator login portal.
    it "links to the administrator login portal from the homepage" do
      get root_path

      expect(response.body).to include(%(href="#{admin_login_path}"), "Administrator login")
    end

    # T-US23-2 (sunny): The administrator portal page loads and offers Google sign-in.
    it "shows the administrator login portal with Google sign-in" do
      get admin_login_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Administrator Login", "Sign in with Google", 'action="/auth/google_oauth2"')
    end

    # T-US23-3 (rainy): An admin who is already signed in and opens the portal again goes straight to the admin page.
    it "skips the portal for an admin who is already signed in" do
      sign_in_as(admin)
      get admin_login_path

      expect(response).to redirect_to(admin_dashboard_path)
    end
  end

  describe "AC-23.2: in the admin portal I enter unique credentials and am redirected to an admin page" do
    # T-US23-4 (sunny): A President who signs in through the admin portal is redirected to the admin dashboard.
    it "redirects a President from the admin portal to the admin dashboard" do
      get admin_login_path
      sign_in_as(admin)

      expect(response).to redirect_to(admin_dashboard_path)
      follow_redirect!
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Admin dashboard", "Welcome, Jordan!")
    end

    # T-US23-5 (sunny): Every role in Member::ADMIN_ROLES (e.g. "Admin") is accepted at the admin portal.
    it "redirects an Admin-role member from the admin portal to the admin dashboard" do
      chair = create_member(email: "chair@example.com", role: "Admin")

      get admin_login_path
      sign_in_as(chair)

      expect(response).to redirect_to(admin_dashboard_path)
    end

    # T-US23-6 (rainy): An Officer who signs in through the admin portal is refused, sent to the homepage, and NOT logged in.
    it "refuses an Officer at the admin portal without logging them in" do
      get admin_login_path
      sign_in_as(officer)

      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq("That account doesn't have administrator access. Please use the member login instead.")
      get dashboard_path
      expect(response).to redirect_to(login_path)
    end

    # T-US23-7 (rainy): A regular Member who signs in through the admin portal is refused and NOT logged in.
    it "refuses a regular member at the admin portal without logging them in" do
      member = create_member(email: "sofia@example.com", role: "Member")

      get admin_login_path
      sign_in_as(member)

      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include("doesn't have administrator access")
      get admin_dashboard_path
      expect(response).to redirect_to(login_path)
    end

    # T-US23-8 (rainy): An unregistered Google account is rejected at the admin portal.
    it "rejects an unregistered Google account at the admin portal" do
      get admin_login_path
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

  describe "AC-23.3: from the admin page I can add events and add members/officers (buttons only for now)" do
    before { sign_in_as(admin) }

    # T-US23-10 (sunny): The admin dashboard shows the "Add event" and "Add member / officer" buttons.
    it "shows the Add event and Add member / officer buttons" do
      get admin_dashboard_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Add event", "Add member / officer")
    end

    # T-US23-11 (rainy): The buttons are disabled until their features are built, so clicking them can't fail silently.
    it "disables the buttons until their features exist" do
      get admin_dashboard_path

      expect(response.body).to match(%r{<button[^>]*disabled[^>]*>Add event</button>})
      expect(response.body).to match(%r{<button[^>]*disabled[^>]*>Add member / officer</button>})
      expect(response.body).to include("These actions are coming in a future sprint.")
    end

    # T-US23-12 (sunny): The admin's navigation links to both the admin dashboard and their own attendance page.
    it "shows admin navigation links" do
      get admin_dashboard_path

      expect(response.body).to include(%(href="#{admin_dashboard_path}"), %(href="#{dashboard_path}"))
    end
  end
end
