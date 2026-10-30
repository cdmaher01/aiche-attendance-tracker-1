require "rails_helper"

# US-12: As an admin, I want to be able to grant/revoke admin status,
# so that I can update the privileges when new officers are elected.
#
# Design: only the President can open /admin/privileges or use its actions. Only admins see the
# attendance list on an event page (AC-12.2, AC-12.3).
RSpec.describe "US-12 Grant and revoke admin status", type: :request do
     let!(:president)    {
 create_member(email: "jordan@example.com", first_name: "Jordan", last_name: "Kim",
role: "President") }
     let!(:other_officer) {
     create_member(email: "casey@example.com",  first_name: "Casey",  last_name: "Lee",
 role: "Officer") }
     let!(:officer)      {
    create_member(email: "maya@example.com",   first_name: "Maya",   last_name: "Patel",
role: "Officer") }
     let!(:other_member) {
    create_member(email: "sofia@example.com",  first_name: "Sofia",  last_name: "Martinez") }
     let!(:other_attendee) {
    create_member(email: "riley@example.com", first_name: "Riley", last_name: "Garcia") }
     let!(:event) {
    Event.create!(event_name: "Fall General Meeting", event_time: 2.days.ago,
event_type: "General Meeting") }

     before do
          Attendance.create!(member: other_attendee, event: event, role_at_check_in: other_attendee.role,
   time_of_check_in: 2.days.ago)
     end

     describe "AC-12.1: the President can select a member and grant officer privileges" do
          before { sign_in_as(president) }

          # T-US12-1-1 (sunny): The President grants officer status to a member.
          it "grants admin status to the selected member" do
               get admin_privileges_path
               expect(response.body).to include("Sofia Martinez",
         %(action="#{grant_admin_privilege_path(other_member)}"))

               patch grant_admin_privilege_path(other_member)

               expect(response).to redirect_to(admin_privileges_path)
               expect(flash[:notice]).to eq("Sofia Martinez is now an officer.")
               expect(other_member.reload.role.role_name).to eq("Officer")
          end

          # T-US12-1-2 (rainy): Granting admin to someone who is already an admin changes nothing.
          it "does not change a member who is already an admin" do
               patch grant_admin_privilege_path(other_officer)

               expect(flash[:alert]).to eq("Casey Lee is already an admin.")
               expect(other_officer.reload.role.role_name).to eq("Officer")
          end
     end

     describe "AC-12.2: after receiving admin privileges, the member's login shows other members' attendance" do
          # T-US12-2-1 (sunny): After the grant, the member logs in to the admin dashboard and sees other members' attendance.
          it "shows other members' attendance after admin is granted" do
               sign_in_as(president)
               patch grant_admin_privilege_path(other_member)

               sign_in_as(other_member)
               expect(response).to redirect_to(admin_dashboard_path)

               get event_path(event)
               expect(response.body).to include("Attendance (1)", "Riley Garcia")
          end

          # T-US12-2-2 (rainy): Before the grant, the same member cannot see other members' attendance.
          it "hides other members' attendance before admin is granted" do
               sign_in_as(other_member)
               get event_path(event)

               expect(response.body).to include("Fall General Meeting")
               expect(response.body).not_to include("Riley Garcia")
          end
     end

     describe "AC-12.3: after admin privileges are revoked, the member can no longer see other members' attendance" do
          # T-US12-3-1 (sunny): After the revoke, the former admin's login hides other members' attendance and admin pages.
          it "hides other members' attendance after admin is revoked" do
               sign_in_as(president)
               patch revoke_admin_privilege_path(other_officer)
               expect(flash[:notice]).to eq("Casey Lee is no longer an admin.")

               sign_in_as(other_officer)
               expect(response).to redirect_to(dashboard_path)

               get event_path(event)
               expect(response.body).not_to include("Riley Garcia")
          end

          # T-US12-3-2 (rainy): Officers cannot access the privileges page or its actions.
          it "blocks an Officer from accessing privileges or revoking another Officer" do
               sign_in_as(officer)

               get admin_privileges_path
               expect(response).to redirect_to(dashboard_path)
               expect(flash[:alert]).to eq("That page is only available to the President.")

               patch revoke_admin_privilege_path(other_officer)
               expect(response).to redirect_to(dashboard_path)
               expect(flash[:alert]).to eq("That page is only available to the President.")
               expect(other_officer.reload.role.role_name).to eq("Officer")
          end
     end

     describe "AC-12.4: only the President can access or use privileges" do
          it "allows the President to access the page and grant officer admin access" do
               sign_in_as(president)

               get admin_privileges_path
               expect(response).to have_http_status(:ok)

               patch grant_admin_privilege_path(other_member)

               expect(response).to redirect_to(admin_privileges_path)
               expect(other_member.reload.role.role_name).to eq("Officer")
               expect(other_member).to be_admin
          end

          it "allows the President to transfer Presidency" do
               sign_in_as(president)

               patch transfer_admin_privilege_path(officer)

               expect(response).to redirect_to(admin_dashboard_path)
               expect(officer.reload.role.role_name).to eq("President")
               expect(president.reload.role.role_name).to eq("Officer")
          end

          [ :officer, :other_member ].each do |role|
               it "blocks #{role} from accessing the privileges page" do
                    actor = public_send(role)
                    sign_in_as(actor)
                    expected_alert = actor.admin? ?
                         "That page is only available to the President." :
                         "That page is only available to administrators."

                    get admin_privileges_path

                    expect(response).to redirect_to(dashboard_path)
                    expect(flash[:alert]).to eq(expected_alert)
               end

               it "blocks #{role} from using grant, revoke, or transfer actions" do
                    actor = public_send(role)
                    actor_role = actor.role.role_name
                    officer_role = officer.role.role_name
                    sign_in_as(actor)
                    expected_alert = actor.admin? ?
                         "That page is only available to the President." :
                         "That page is only available to administrators."

                    [
                         grant_admin_privilege_path(other_member),
                         revoke_admin_privilege_path(other_officer),
                         transfer_admin_privilege_path(officer)
                    ].each do |path|
                         patch path

                         expect(response).to redirect_to(dashboard_path)
                         expect(flash[:alert]).to eq(expected_alert)
                    end

                    expect(actor.reload.role.role_name).to eq(actor_role)
                    expect(officer.reload.role.role_name).to eq(officer_role)
                    expect(other_member.reload.role.role_name).to eq("Member")
                    expect(other_officer.reload.role.role_name).to eq("Officer")
               end
          end
     end
end
