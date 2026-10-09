class SessionsController < ApplicationController
     ADMIN_PORTAL = "admin".freeze

     before_action :redirect_signed_in_member, only: %i[new admin_new]

     # GET /login
     def new
          forget_login_portal
     end

     # GET /admin/login
     # Remember that this sign-in started at the admin portal, so non-admins can be refused.
     def admin_new
          session[:login_portal] = ADMIN_PORTAL
     end

     # GET /auth/google_oauth2/callback
     def create
          member = Member.find_for_google(request.env["omniauth.auth"])
          admin_portal = forget_login_portal == ADMIN_PORTAL

          if member.nil?
               redirect_to root_path,
                           alert: "That Google account isn't registered with AIChE. Ask an officer to add your email."
          elsif admin_portal && !member.admin?
               redirect_to root_path,
                           alert: "That account doesn't have administrator access. Please use the member login instead."
          else
               sign_in(member)
               redirect_to dashboard_path_for(member), notice: "Welcome, #{member.first_name}!"
          end
     end

     # GET /auth/failure
     def failure
          forget_login_portal
          redirect_to root_path, alert: "Google sign-in was cancelled or failed. Please try again."
     end

     # DELETE /logout
     def destroy
          sign_out
          redirect_to root_path, notice: "You have been signed out."
     end

  private

       def redirect_signed_in_member
            redirect_to dashboard_path_for(current_member) if member_signed_in?
       end

       # Clears the remembered portal and returns what it was ("admin" or nil).
       def forget_login_portal
            session.delete(:login_portal)
       end
end
