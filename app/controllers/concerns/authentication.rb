# Session-based sign-in shared by every controller.
module Authentication
     extend ActiveSupport::Concern

     included do
          helper_method :current_member, :member_signed_in?, :dashboard_path_for
     end

  private

       def current_member
            return @current_member if defined?(@current_member)

            @current_member = session[:member_id] && Member.find_by(id: session[:member_id])
       end

       def member_signed_in?
            current_member.present?
       end

       def sign_in(member)
            reset_session # new session id on login prevents session fixation
            session[:member_id] = member.id
            @current_member = member
       end

       def sign_out
            reset_session
            @current_member = nil
       end

       def dashboard_path_for(member)
            member.admin? ? admin_dashboard_path : dashboard_path
       end

       # before_action filters
       def require_login
            return if member_signed_in?

            redirect_to login_path, alert: "Please sign in to continue."
       end

       def require_admin
            return require_login unless member_signed_in?
            return if current_member.admin?

            redirect_to dashboard_path, alert: "That page is only available to administrators."
       end

       def require_president
            return require_login unless member_signed_in?
            return if current_member.role.role_name == "President"

            redirect_to dashboard_path, alert: "That page is only available to the President."
       end
end
