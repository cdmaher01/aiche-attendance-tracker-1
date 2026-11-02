require "rails_helper"

RSpec.describe "In-app Help", type: :request do
     let!(:member) { create_member(email: "member@example.com") }
     let!(:admin) { create_member(email: "admin@example.com", role: "Admin") }

     describe "Help navigation" do
          it "T-HELP-1 (sunny): shows a Help link to every visitor" do
               get root_path

               expect(response).to have_http_status(:ok)
               expect(response.body).to include(%(href="#{help_path}"), "Help")
          end

          it "T-HELP-2 (sunny): routes guests to the member guide" do
               get help_path

               expect(response).to redirect_to(help_guide_path("user"))
          end

          it "T-HELP-3 (sunny): routes members to the member guide" do
               sign_in_as(member)

               get help_path

               expect(response).to redirect_to(help_guide_path("user"))
          end

          it "T-HELP-4 (sunny): routes administrators to the administrator guide" do
               sign_in_as(admin)

               get help_path

               expect(response).to redirect_to(help_guide_path("admin"))
          end
     end

     describe "Member user guide" do
          it "T-HELP-5 (sunny): renders the user guide for unauthenticated visitors" do
               get help_guide_path("user")

               expect(response).to have_http_status(:ok)
               expect(response.body).to include(
                 "AIChE Attendance: Member User Guide and Training Manual",
                 "Getting started",
                 "Check in or correct a missing attendance record"
               )
          end

          it "T-HELP-6 (rainy): does not expose the admin guide to a member" do
               sign_in_as(member)

               get help_guide_path("admin")

               expect(response).to redirect_to(dashboard_path)
               expect(flash[:alert]).to eq("That page is only available to administrators.")
          end

          it "T-HELP-7 (rainy): redirects guests who request the admin guide to sign in" do
               get help_guide_path("admin")

               expect(response).to redirect_to(login_path)
               expect(flash[:alert]).to eq("Please sign in to continue.")
          end
     end

     describe "Administrator guide switching" do
          before { sign_in_as(admin) }

          it "T-HELP-8 (sunny): renders the admin guide and a switch to the user guide" do
               get help_guide_path("admin")

               expect(response).to have_http_status(:ok)
               expect(response.body).to include(
                 "AIChE Attendance: Administrator Guide",
                 %(href="#{help_guide_path("user")}"),
                 "Switch to the member user guide"
               )
          end

          it "T-HELP-9 (sunny): lets an admin switch back from the user guide" do
               get help_guide_path("user")

               expect(response).to have_http_status(:ok)
               expect(response.body).to include(
                 %(href="#{help_guide_path("admin")}"),
                 "Switch back to the administrator guide"
               )
          end
     end
end
