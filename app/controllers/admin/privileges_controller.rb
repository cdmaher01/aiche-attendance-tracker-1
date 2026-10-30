module Admin
     # Lets admins grant or revoke admin status when new officers are elected.
     # Admin::BaseController already blocks anyone who isn't an admin (AC-12.4).
     class PrivilegesController < BaseController
          before_action :require_president
          GRANTED_ROLE = "Officer".freeze
          REVOKED_ROLE = "Member".freeze

          before_action :set_member, only: [ :grant, :revoke, :transfer ]

          # GET /admin/privileges
          def index
               @members = Member.includes(:role).order(:last_name, :first_name)
          end

          # PATCH /admin/privileges/:id/grant
          def grant
               if @member.admin?
                    redirect_to admin_privileges_path,
                    alert: "#{@member.full_name} is already an admin."
               else
                    @member.update!(role: GRANTED_ROLE)
                    redirect_to admin_privileges_path,
                    notice: "#{@member.full_name} is now an officer."
               end
          end

          # PATCH /admin/privileges/:id/revoke
          # Admins can't revoke themselves, so the chapter always keeps at least one admin.
          def revoke
               if @member == current_member
                    redirect_to admin_privileges_path,
                    alert: "You can't revoke your own admin status."
               elsif !@member.admin?
                    redirect_to admin_privileges_path,
                    alert: "#{@member.full_name} is not an admin."
               else
                    @member.update!(role: REVOKED_ROLE)
                    redirect_to admin_privileges_path,
                    notice: "#{@member.full_name} is no longer an admin."
               end
          end

          def transfer
               if @member == current_member
                    redirect_to admin_privileges_path,
                    alert: "You can't transfer Presidency to yourself."
               else
                    @member.update!(role: "President")
                    current_member.update!(role: "Officer")
                    redirect_to admin_dashboard_path,
                    notice: "#{@member.full_name} is now President."
               end
          end

          private
               def set_member
                    @member = Member.find(params[:id])
               end
          end
     end
