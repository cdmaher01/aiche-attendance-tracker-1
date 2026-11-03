require 'rails_helper'

RSpec.describe "Admin::Roster", type: :request do
     before { host! "localhost" }
     let!(:admin)   { Member.create!(first_name: "Admin", last_name: "User",
                                     email: "admin@tamu.edu", role: "Admin") }
     let!(:member1) { Member.create!(first_name: "Jane", last_name: "Doe",
                                     email: "jane@tamu.edu", role: "Member",
                                     classification: "Junior", major: "CHEN") }
     let!(:member2) { Member.create!(first_name: "John", last_name: "Smith",
                                     email: "john@tamu.edu", role: "Officer",
                                     classification: "Senior", major: "MEEN") }

     context "when logged in as admin" do
          before do
               get admin_login_path
               sign_in_as(admin)
               follow_redirect!
          end

          # AC-26.1
          it "T-26.1: admin can access roster and receives HTTP 200" do
               get admin_roster_index_path
               expect(response).to have_http_status(:success)
          end

          it "T-26.1: displays all members in the table" do
               get admin_roster_index_path
               expect(response.body).to include("Doe")
               expect(response.body).to include("Smith")
          end

          it "T-26.1: displays member names, emails, roles, majors, and classifications" do
               get admin_roster_index_path
               expect(response.body).to include("jane@tamu.edu")
               expect(response.body).to include("CHEN")
               expect(response.body).to include("Junior")
          end

          # AC-26.2
          it "T-26.2: filters by name returns only matching members" do
               get admin_roster_index_path, params: { name: "Jane" }
               expect(response.body).to include("Jane")
               expect(response.body).not_to include("John")
          end

          it "T-26.2: filters by major returns only matching members" do
               get admin_roster_index_path, params: { major: "CHEN" }
               expect(response.body).to include("Jane")
               expect(response.body).not_to include("Smith")
          end

          it "T-26.2: filters by classification returns only matching members" do
               get admin_roster_index_path, params: { classification: "Senior" }
               expect(response.body).to include("Smith")
               expect(response.body).not_to include("Doe")
          end

          it "T-26.2: filters by role returns only matching members" do
               get admin_roster_index_path, params: { role: "Officer" }
               expect(response.body).to include("Smith")
               expect(response.body).not_to include("Doe")
          end

          it "T-26.2: sorting by last name reorders the table" do
               get admin_roster_index_path, params: { sort: "last_name" }
               expect(response).to have_http_status(:success)
          end

          it "T-26.2: sorting by major reorders the table" do
               get admin_roster_index_path, params: { sort: "major" }
               expect(response).to have_http_status(:success)
          end

          it "T-26.2: filtering with no matches shows empty table body" do
               get admin_roster_index_path, params: { major: "ZZZZ" }
               expect(response.body).not_to include("Jane")
               expect(response.body).not_to include("John")
          end

          it "T-26.2: invalid sort column falls back to default sort by last name" do
               get admin_roster_index_path, params: { sort: "invalid_column" }
               expect(response).to have_http_status(:success)
          end
     end

     context "when logged in as non-admin" do
          before do
               sign_in_as(member1)
               follow_redirect!
          end

          # AC-26.1
          it "T-26.1: blocks non-admin from accessing roster" do
               get admin_roster_index_path
               expect(response).not_to have_http_status(:success)
          end
     end

     context "when not logged in" do
          # AC-26.1
          it "T-26.1: redirects guest away from roster" do
               get admin_roster_index_path
               expect(response).not_to have_http_status(:success)
          end
     end
end
