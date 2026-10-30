require 'rails_helper'

RSpec.describe "Admin::Members", type: :request do
     before { host! "localhost" }

     let!(:admin) { create_member(email: "admin@example.com", role: "Admin") }
     let!(:member) { create_member(email: "member@example.com", role: "Member") }
     let!(:managed_member) { create_member(email: "managed@example.com", role: "Member") }
     let(:member_attributes) do
          {
            first_name: "New",
            last_name: "Member",
            email: "new-member@example.com",
            classification: "Sophomore",
            major: "MEEN"
          }
     end

     describe "GET /new" do
          it "T-16.1: allows an admin to access the new member form" do
               sign_in_as(admin)

               get new_admin_member_path

               expect(response).to have_http_status(:success)
          end

          it "T-16.1: redirects a non-admin away from the new member form" do
               sign_in_as(member)

               get new_admin_member_path

               expect(response).to redirect_to(dashboard_path)
               expect(flash[:alert]).to eq("That page is only available to administrators.")
          end
     end

     describe "GET /edit" do
          it "T-16.1: allows an admin to access a member edit form" do
               sign_in_as(admin)

               get edit_admin_member_path(managed_member)

               expect(response).to have_http_status(:success)
          end

          it "T-16.1: redirects a non-admin away from a member edit form" do
               sign_in_as(member)

               get edit_admin_member_path(managed_member)

               expect(response).to redirect_to(dashboard_path)
               expect(flash[:alert]).to eq("That page is only available to administrators.")
          end
     end

     describe "POST /admin/members" do
          it "creates a member and assigns the Member role" do
               sign_in_as(admin)

               expect {
                    post admin_members_path,
params: { member: member_attributes.merge(role: "Admin") }
               }.to change(Member, :count).by(1)

               created_member = Member.find_by!(email: "new-member@example.com")
               expect(created_member.role.role_name).to eq("Member")
               expect(response).to redirect_to(admin_roster_index_path)
               expect(flash[:notice]).to eq("Member created successfully.")
          end

          it "renders the new form when member data is invalid" do
               sign_in_as(admin)

               expect {
                    post admin_members_path, params: { member: member_attributes.merge(email: "") }
               }.not_to change(Member, :count)

               expect(response).to have_http_status(:unprocessable_content)
               expect(response.body).to include("New Member")
          end

          it "rejects a non-admin creating a member" do
               sign_in_as(member)

               expect {
                    post admin_members_path, params: { member: member_attributes }
               }.not_to change(Member, :count)

               expect(response).to redirect_to(dashboard_path)
          end
     end

     describe "PATCH /admin/members/:id" do
          it "updates permitted member attributes without changing the role" do
               sign_in_as(admin)

               patch admin_member_path(managed_member),
                     params: { member: { first_name: "Updated", email: "updated@example.com",
      role: "Admin" } }

               expect(managed_member.reload).to have_attributes(
                 first_name: "Updated",
                 email: "updated@example.com"
               )
               expect(managed_member.role.role_name).to eq("Member")
               expect(response).to redirect_to(admin_roster_index_path)
               expect(flash[:notice]).to eq("Member updated successfully.")
          end

          it "renders the edit form when member data is invalid" do
               sign_in_as(admin)

               patch admin_member_path(managed_member),
                     params: { member: { email: "" } }

               expect(response).to have_http_status(:unprocessable_content)
               expect(response.body).to include("Edit Member")
               expect(managed_member.reload.email).to eq("managed@example.com")
          end

          it "rejects a non-admin updating a member" do
               sign_in_as(member)

               patch admin_member_path(managed_member),
                     params: { member: { first_name: "Unauthorized" } }

               expect(response).to redirect_to(dashboard_path)
               expect(managed_member.reload.first_name).to eq("Test")
          end
     end

     describe "DELETE /admin/members/:id" do
          it "deletes a member" do
               sign_in_as(admin)

               expect {
                    delete admin_member_path(managed_member)
               }.to change(Member, :count).by(-1)

               expect(response).to redirect_to(admin_roster_index_path)
               expect(flash[:notice]).to eq("Member deleted successfully.")
          end

          it "rejects a non-admin deleting a member" do
               sign_in_as(member)

               expect {
                    delete admin_member_path(managed_member)
               }.not_to change(Member, :count)

               expect(response).to redirect_to(dashboard_path)
               expect(Member.exists?(managed_member.id)).to be true
          end
     end
end
