require "rails_helper"

# US-12: As an admin, I want to be able to grant/revoke admin status,
# so that I can update the privileges when new officers are elected.
#
# Design: any admin (Member::ADMIN_ROLES, so President or Admin) can open /admin/privileges.
# Officers and members without admin status cannot (AC-12.4). Granting sets the member's role to
# "Admin" and revoking sets it to "Member". Admins can't revoke themselves, so the chapter always
# keeps at least one admin. Only admins see the attendance list on an event page (AC-12.2, AC-12.3).
RSpec.describe "US-12 Grant and revoke admin status", type: :request do
     let!(:president)    {
 create_member(email: "jordan@example.com", first_name: "Jordan", last_name: "Kim",
role: "President") }
     let!(:admin)        {
    create_member(email: "casey@example.com",  first_name: "Casey",  last_name: "Lee",
role: "Admin") }
     let!(:officer)      {
    create_member(email: "maya@example.com",   first_name: "Maya",   last_name: "Patel",
role: "Officer") }
     let!(:other_member) {
    create_member(email: "sofia@example.com",  first_name: "Sofia",  last_name: "Martinez") }
     let!(:event) {
    Event.create!(event_name: "Fall General Meeting", event_time: 2.days.ago,
event_type: "General Meeting") }

     before do
          Attendance.create!(member: other_member, event: event, role_at_check_in: other_member.role,
   time_of_check_in: 2.days.ago)
     end

     describe "AC-12.1: an existing officer with admin status can select a member and grant them admin privileges" do
          before { sign_in_as(president) }

          # T-US12-1-1 (sunny): An admin selects an officer from the privileges page and grants them admin.
          it "grants admin status to the selected member" do
               get admin_privileges_path
               expect(response.body).to include("Maya Patel",
         %(action="#{grant_admin_privilege_path(officer)}"))

               patch grant_admin_privilege_path(officer)

               expect(response).to redirect_to(admin_privileges_path)
               expect(flash[:notice]).to eq("Maya Patel is now an admin.")
               expect(officer.reload.role.role_name).to eq("Admin")
          end

          # T-US12-1-2 (rainy): Granting admin to someone who is already an admin changes nothing.
          it "does not change a member who is already an admin" do
               patch grant_admin_privilege_path(admin)

               expect(flash[:alert]).to eq("Casey Lee is already an admin.")
               expect(admin.reload.role.role_name).to eq("Admin")
          end
     end

     describe "AC-12.2: after receiving admin privileges, the member's login shows other members' attendance" do
          # T-US12-2-1 (sunny): After the grant, the member logs in to the admin dashboard and sees other members' attendance.
          it "shows other members' attendance after admin is granted" do
               sign_in_as(president)
               patch grant_admin_privilege_path(officer)

               sign_in_as(officer)
               expect(response).to redirect_to(admin_dashboard_path)

               get event_path(event)
               expect(response.body).to include("Attendance (1)", "Sofia Martinez")
          end

          # T-US12-2-2 (rainy): Before the grant, the same member cannot see other members' attendance.
          it "hides other members' attendance before admin is granted" do
               sign_in_as(officer)
               get event_path(event)

               expect(response.body).to include("Fall General Meeting")
               expect(response.body).not_to include("Sofia Martinez")
          end
     end

     describe "AC-12.3: after admin privileges are revoked, the member can no longer see other members' attendance" do
          # T-US12-3-1 (sunny): After the revoke, the former admin's login hides other members' attendance and admin pages.
          it "hides other members' attendance after admin is revoked" do
               sign_in_as(president)
               patch revoke_admin_privilege_path(admin)
               expect(flash[:notice]).to eq("Casey Lee is no longer an admin.")

               sign_in_as(admin)
               expect(response).to redirect_to(dashboard_path)

               get event_path(event)
               expect(response.body).not_to include("Sofia Martinez")
          end

          # T-US12-3-2 (rainy): An admin can't revoke their own admin status, and a non-admin can't be revoked.
          it "refuses to revoke your own admin status or a non-admin" do
               sign_in_as(admin)

               patch revoke_admin_privilege_path(admin)
               expect(flash[:alert]).to eq("You can't revoke your own admin status.")
               expect(admin.reload).to be_admin

               patch revoke_admin_privilege_path(other_member)
               expect(flash[:alert]).to eq("Sofia Martinez is not an admin.")
               expect(other_member.reload.role.role_name).to eq("Member")
          end
     end

     describe "AC-12.4: only admins can grant or revoke admin privileges" do
          # T-US12-4-1 (sunny): Any admin, not just the President, can grant and revoke admin status.
          it "lets any admin grant and revoke admin" do
               sign_in_as(admin)
               get admin_dashboard_path
               expect(response.body).to include(%(href="#{admin_privileges_path}"))

               patch grant_admin_privilege_path(officer)
               expect(officer.reload.role.role_name).to eq("Admin")

               patch revoke_admin_privilege_path(officer)
               expect(officer.reload.role.role_name).to eq("Member")
          end

          # T-US12-4-2 (rainy): An officer who hasn't been granted admin cannot grant admin status.
          it "blocks an officer without admin status from granting admin" do
               sign_in_as(officer)
               patch grant_admin_privilege_path(officer)

               expect(response).to redirect_to(dashboard_path)
               expect(flash[:alert]).to eq("That page is only available to administrators.")
               expect(officer.reload.role.role_name).to eq("Officer")
          end
     end
end
