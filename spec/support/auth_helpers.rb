# Helpers shared by the authentication specs (US-4 and US-23).
module AuthHelpers
     # Creates a row in `members`. The role decides member vs. admin access.
     def create_member(email:, role: "Member", first_name: "Test", last_name: "User")
          Member.create!(first_name:, last_name:, email:, role:)
     end

     # Makes OmniAuth act as if Google verified this email address.
     def mock_google_auth(email)
          OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new(
            provider: "google_oauth2",
            uid: "uid-#{email}",
            info: { email: email, name: "Test User" }
          )
     end

     # Simulates Google redirecting back to our callback after the user picks this account.
     # To sign in "through the admin portal", call `get admin_login_path` first.
     def sign_in_with_google(email)
          mock_google_auth(email)
          get "/auth/google_oauth2/callback"
     end

     def sign_in_as(member)
          sign_in_with_google(member.email)
     end
end
