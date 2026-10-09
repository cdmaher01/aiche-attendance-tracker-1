require 'rails_helper'

RSpec.describe "Admin::Rosters", type: :request do
     let!(:member1) {
 Member.create!(first_name: "Jane", last_name: "Doe",   email: "jane@example.com", role: "member",
classification: "Junior", major: "CHEN") }
     let!(:member2) {
    Member.create!(first_name: "John", last_name: "Smith", email: "john@example.com", role: "officer",
classification: "Senior", major: "MEEN") }

  # US-13: the roster is admin-only, so sign in as an admin first.
  before { sign_in_as(create_member(email: "admin@example.com", role: "President", first_name: "Avery", last_name: "Admin")) }

  describe "GET /admin/roster" do
    it "returns http success" do
      get admin_roster_index_path
      expect(response).to have_http_status(:success)
    end

          it "displays all members" do
               get admin_roster_index_path
               expect(response.body).to include("Doe")
               expect(response.body).to include("Smith")
          end

          it "filters by name" do
               get admin_roster_index_path, params: { name: "Jane" }
               expect(response.body).to include("Jane")
               expect(response.body).not_to include("John")
          end

          it "filters by major" do
               get admin_roster_index_path, params: { major: "CHEN" }
               expect(response.body).to include("Jane")
               expect(response.body).not_to include("Smith")
          end

          it "filters by classification" do
               get admin_roster_index_path, params: { classification: "Senior" }
               expect(response.body).to include("Smith")
               expect(response.body).not_to include("Doe")
          end

          it "filters by role" do
               get admin_roster_index_path, params: { role: "officer" }
               expect(response.body).to include("Smith")
               expect(response.body).not_to include("Doe")
          end
     end
end
