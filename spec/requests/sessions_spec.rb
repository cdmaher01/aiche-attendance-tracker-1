require "rails_helper"

# Supporting tests for sign-out and session handling shared by US-4 and US-23.
RSpec.describe "Sessions", type: :request do
     let!(:member) { create_member(email: "sofia@example.com") }

     # T-SESS-1 (sunny): Signing out ends the session and returns to the homepage.
     it "signs the member out" do
          sign_in_as(member)
          delete logout_path

          expect(response).to redirect_to(root_path)
          expect(flash[:notice]).to eq("You have been signed out.")
          get dashboard_path
          expect(response).to redirect_to(login_path)
     end

     # T-SESS-2 (rainy): Signing out when nobody is signed in is harmless.
     it "handles sign-out when nobody is signed in" do
          delete logout_path

          expect(response).to redirect_to(root_path)
     end

     # T-SESS-3 (rainy): A signed-in member who opens either login page again is sent to their dashboard instead of logging in twice.
     it "redirects a signed-in member away from the login pages" do
          sign_in_as(member)

          get login_path
          expect(response).to redirect_to(dashboard_path)
          get admin_login_path
          expect(response).to redirect_to(dashboard_path)
     end

     # T-SESS-4 (rainy): Sign-out is not available via GET, so a link on another site can't sign a user out.
     it "does not allow sign-out with GET" do
          get "/logout"

          expect(response).to have_http_status(:not_found)
     end

     # T-SESS-5 (rainy): A cancelled sign-in at the admin portal doesn't carry the admin-portal flag into the next attempt.
     it "clears the admin-portal flag when Google sign-in fails" do
          get admin_login_path
          OmniAuth.config.mock_auth[:google_oauth2] = :access_denied
          get "/auth/google_oauth2/callback"
          follow_redirect!

          sign_in_as(member)
          expect(response).to redirect_to(dashboard_path)
     end
end
