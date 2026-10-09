module Admin
  # Lets admins grant or revoke admin status when new officers are elected.
  # Admin::BaseController already blocks anyone who isn't an admin (AC-12.4).
  class PrivilegesController < BaseController
    GRANTED_ROLE = "Admin".freeze

    before_action :set_member, only: [ :grant ]

    # GET /admin/privileges
    def index
      @members = Member.includes(:role).order(:last_name, :first_name)
    end

    # PATCH /admin/privileges/:id/grant
    def grant
      if @member.admin?
        redirect_to admin_privileges_path, alert: "#{@member.full_name} is already an admin."
      else
        @member.update!(role: GRANTED_ROLE)
        redirect_to admin_privileges_path, notice: "#{@member.full_name} is now an admin."
      end
    end

    private

    def set_member
      @member = Member.find(params[:id])
    end
  end
end