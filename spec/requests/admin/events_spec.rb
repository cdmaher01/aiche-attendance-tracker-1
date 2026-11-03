require "rails_helper"

RSpec.describe "Admin event management", type: :request do
     before { host! "www.example.com" }

     let!(:admin) { create_member(email: "admin@example.com", role: "Admin") }
     let!(:member) { create_member(email: "member@example.com") }
     let!(:officer) {
    create_member(email: "officer@example.com", role: "Officer", first_name: "Maya",
last_name: "Patel") }
     let!(:event_type) { EventType.create!(event_type: "Workshop") }
     let!(:event) do
          Event.create!(event_name: "Existing Event", event_time: Time.zone.local(2026, 10, 15, 17, 30),
                        event_location: "ZACH 102", event_info: "Original description", event_type: event_type,
                        officers: [ officer ])
     end

     let(:event_params) do
          { event_name: "Resume Workshop", event_time: "2026-11-05T18:30", event_location: "Rudder Theatre",
            event_info: "Bring your resume.", event_type_id: event_type.id, officer_ids: [ officer.id ] }
     end

     # T-US17-1 (sunny): An admin creates an event with all six data items.
     it "creates an event with all six data items" do
          sign_in_as(admin)

          post admin_events_path, params: { event: event_params }

          created_event = Event.find_by!(event_name: "Resume Workshop")
          expect(response).to redirect_to(admin_events_path)
          expect(created_event).to have_attributes(event_time: Time.zone.parse("2026-11-05 18:30"),
                                                   event_location: "Rudder Theatre", event_info: "Bring your resume.",
                                                   event_type: event_type)
          expect(created_event.officer_ids).to contain_exactly(officer.id)
     end

     # T-US17-2 (rainy): Invalid event data is not saved.
     it "rejects an event with a missing name" do
          sign_in_as(admin)

          post admin_events_path, params: { event: event_params.merge(event_name: "") }

          expect(response).to have_http_status(:unprocessable_content)
          expect(response.body).to include("Event name can&#39;t be blank")
          expect(Event.find_by(event_name: "Resume Workshop")).to be_nil
     end

     # T-US17-3 (sunny): A created event appears on the main events page.
     it "shows a newly created event on the main events page" do
          sign_in_as(admin)

          post admin_events_path, params: { event: event_params }
          get events_path

          expect(response.body).to include("Resume Workshop", "Rudder Theatre",
"Bring your resume.")
     end

     # T-US17-4 (rainy): A rejected event does not appear on the main events page.
     it "does not show an invalid event on the main events page" do
          sign_in_as(admin)

          post admin_events_path, params: { event: event_params.merge(event_name: "") }
          get events_path

          expect(response.body).not_to include("Resume Workshop", "Bring your resume.")
     end

     # T-US17-5 (sunny): An authorized admin can submit event creation.
     it "allows an admin to submit event creation" do
          sign_in_as(admin)

          post admin_events_path, params: { event: event_params }

          expect(response).to redirect_to(admin_events_path)
     end

     # T-US17-6 (rainy): A non-admin cannot submit event creation.
     it "rejects non-admin event creation" do
          sign_in_as(member)

          post admin_events_path, params: { event: event_params }

          expect(response).to redirect_to(dashboard_path)
          expect(Event.find_by(event_name: "Resume Workshop")).to be_nil
     end

     # T-US18-1 (sunny): An admin updates all six event data items.
     it "updates all six event data items" do
          sign_in_as(admin)

          patch admin_event_path(event),
      params: { event: event_params.merge(event_name: "Updated Workshop") }

          expect(response).to redirect_to(admin_events_path)
          expect(event.reload).to have_attributes(event_name: "Updated Workshop", event_time: Time.zone.parse("2026-11-05 18:30"),
                                                   event_location: "Rudder Theatre", event_info: "Bring your resume.",
                                                   event_type: event_type)
          expect(event.officer_ids).to contain_exactly(officer.id)
     end

     # T-US18-2 (rainy): Invalid event data does not overwrite an existing event.
     it "preserves an event when its update is invalid" do
          sign_in_as(admin)

          patch admin_event_path(event), params: { event: event_params.merge(event_name: "") }

          expect(response).to have_http_status(:unprocessable_content)
          expect(event.reload).to have_attributes(event_name: "Existing Event", event_time: Time.zone.local(2026, 10, 15, 17, 30),
                                                   event_location: "ZACH 102", event_info: "Original description",
                                                   event_type: event_type)
          expect(event.officer_ids).to contain_exactly(officer.id)
     end

     # T-US18-3 (sunny): Updated event data appears on the main events page.
     it "shows updated event data on the main events page" do
          sign_in_as(admin)

          patch admin_event_path(event),
      params: { event: event_params.merge(event_name: "Updated Workshop") }
          get events_path

          expect(response.body).to include("Updated Workshop", "Rudder Theatre",
"Bring your resume.")
     end

     # T-US18-4 (rainy): A rejected update leaves the original event on the main page.
     it "shows original event data after a rejected update" do
          sign_in_as(admin)

          patch admin_event_path(event), params: { event: event_params.merge(event_name: "") }
          get events_path

          expect(response.body).to include("Existing Event", "Original description")
          expect(response.body).not_to include("Resume Workshop")
     end

     # T-US18-5 (sunny): An authorized admin can submit an event update.
     it "allows an admin to submit an event update" do
          sign_in_as(admin)

          patch admin_event_path(event), params: { event: event_params }

          expect(response).to redirect_to(admin_events_path)
     end

     # T-US18-6 (rainy): A non-admin cannot submit an event update.
     it "rejects non-admin event updates" do
          sign_in_as(member)

          patch admin_event_path(event),
      params: { event: event_params.merge(event_name: "Unauthorized update") }

          expect(response).to redirect_to(dashboard_path)
          expect(event.reload.event_name).to eq("Existing Event")
     end

     # T-US19-1 (sunny): An admin deletes an event.
     it "deletes an event" do
          sign_in_as(admin)

          delete admin_event_path(event)

          expect(response).to redirect_to(admin_events_path)
          expect(Event).not_to exist(event.id)
     end

     # T-US19-2 (rainy): Deleting an unknown event does not affect an existing event.
     it "does not delete a nonexistent event" do
          sign_in_as(admin)

          delete admin_event_path(-1)

          expect(response).to have_http_status(:not_found)
          expect(Event).to exist(event.id)
     end

     # T-US19-3 (sunny): An authorized admin can submit event deletion.
     it "allows an admin to submit event deletion" do
          sign_in_as(admin)

          delete admin_event_path(event)

          expect(response).to redirect_to(admin_events_path)
     end

     # T-US19-4 (rainy): A non-admin cannot submit event deletion.
     it "rejects non-admin event deletion" do
          sign_in_as(member)

          delete admin_event_path(event)

          expect(response).to redirect_to(dashboard_path)
          expect(Event).to exist(event.id)
     end

     # T-US19-5 (sunny): The delete control requires confirmation from an admin.
     it "renders a confirmation prompt for deletion" do
          sign_in_as(admin)

          get admin_events_path

          expect(response.body).to include("data-turbo-confirm=", "This cannot be undone.")
     end

     # T-US19-6 (rainy): Loading the delete control without confirming does not delete an event.
     it "does not delete an event until the delete request is submitted" do
          sign_in_as(admin)

          get admin_events_path

          expect(Event).to exist(event.id)
     end
end
