require 'rails_helper'

RSpec.describe "Api::Attendance", type: :request do
     before { host! "localhost" }
     let!(:event) { Event.create!(
       event_name: "Test Event",
       event_time: DateTime.now + 1.day,
       event_type: "Social"
     )}
     let!(:member) { Member.create!(
       first_name:     "Jane",
       last_name:      "Doe",
       email:          "jane@tamu.edu",
       role:           "Member",
       classification: "Junior",
       major:          "CHEN"
     )}

     let(:valid_headers) { {
       "Content-Type" => "application/json",
       "X-Api-Key"    => "test-api-key"
     }}

     let(:valid_params) { {
       email:          "jane@tamu.edu",
       first_name:     "Jane",
       last_name:      "Doe",
       classification: "Junior",
       major:          "CHEN",
       id:       event.id.to_s,
       timestamp:      Time.current.to_s
     }}

     describe "POST /api/attendance" do
          before do
               allow(ENV).to receive(:[]).and_call_original
               allow(ENV).to receive(:[]).with("ATTENDANCE_API_KEY").and_return("test-api-key")
          end

          # AC-10.1
          it "T-10.1: accepts a form submission and returns 200" do
               post "/api/attendance", params: valid_params.to_json, headers: valid_headers
               expect(response).to have_http_status(:ok)
          end

          # AC-10.2 / AC-10.3
          it "T-10.2/10.3: creates an attendance record for an existing member" do
               expect {
                    post "/api/attendance", params: valid_params.to_json, headers: valid_headers
               }.to change(Attendance, :count).by(1)
          end

          # AC-11.1 / AC-11.2
          it "T-11.1/11.2: creates a new member profile when no match is found" do
               new_params = valid_params.merge(email: "new@tamu.edu",
                                               first_name: "New",
                                               last_name: "Member")
               expect {
                    post "/api/attendance", params: new_params.to_json, headers: valid_headers
               }.to change(Member, :count).by(1)
          end

          # AC-11.3
          it "T-11.3: new member profile is accurately reflected in the database" do
               new_params = valid_params.merge(email: "new2@tamu.edu",
                                               first_name: "New",
                                               last_name: "Member",
                                               classification: "Sophomore",
                                               major: "MEEN")
               post "/api/attendance", params: new_params.to_json, headers: valid_headers
               new_member = Member.find_by(email: "new2@tamu.edu")
               expect(new_member.first_name).to eq("New")
               expect(new_member.classification).to eq("Sophomore")
               expect(new_member.major).to eq("MEEN")
          end

          # AC-11.4
          it "T-11.4: auto-created profiles are flagged for officer review" do
               new_params = valid_params.merge(email: "new3@tamu.edu",
                                               first_name: "New",
                                               last_name: "Member")
               post "/api/attendance", params: new_params.to_json, headers: valid_headers
               expect(Member.find_by(email: "new3@tamu.edu").auto_created).to be true
          end

          it "returns 404 for a nonexistent event" do
               post "/api/attendance",
                    params: valid_params.merge(id: "-1").to_json,
                    headers: valid_headers
               expect(response).to have_http_status(:not_found)
          end

          it "returns 401 for a missing API key" do
               post "/api/attendance",
                    params: valid_params.to_json,
                    headers: { "Content-Type" => "application/json" }
               expect(response).to have_http_status(:unauthorized)
          end

          it "returns 401 for an incorrect API key" do
               post "/api/attendance",
                    params: valid_params.to_json,
                    headers: valid_headers.merge("X-Api-Key" => "wrong_key")
               expect(response).to have_http_status(:unauthorized)
          end

          it "returns 422 for invalid member data" do
               post "/api/attendance",
                    params: valid_params.merge(email: "").to_json,
                    headers: valid_headers
               expect(response).to have_http_status(:unprocessable_entity)
          end
     end
end
