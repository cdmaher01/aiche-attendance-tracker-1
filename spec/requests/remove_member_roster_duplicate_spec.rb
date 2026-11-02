require "rails_helper"

# Remove the duplicate "Member roster" button from the admin dashboard.
#
# The dashboard had two buttons ("Member roster" and "Manage members") that both opened the same
# page (/admin/roster). "Member roster" was removed; "Manage members" is now the only way in from
# the dashboard, and its tooltip covers what both buttons used to describe. The roster page itself
# and all member management (search, filter, sort, add, edit, delete, attendance) are unchanged.
RSpec.describe "Remove duplicate Member roster button", type: :request do
     let!(:admin) do
          create_member(email: "avery.adams@tamu.edu", role: "President",
                        first_name: "Avery", last_name: "Adams")
     end
     let!(:member) do
          create_member(email: "sofia.martinez@tamu.edu", first_name: "Sofia",
                        last_name: "Martinez")
     end

     def html = Nokogiri::HTML(response.body, nil, "UTF-8")
     def dashboard_buttons = html.css(".actions a.button")
     def button_labels = dashboard_buttons.map { |link| link.text.strip }
     def roster_links = dashboard_buttons.select { |link| link["href"] == admin_roster_index_path }
     def roster_last_names
          html.css("table.roster-table tbody tr td:first-child").map { |td| td.text.strip }
     end

     context "when signed in as an administrator" do
          before { sign_in_as(admin) }

          describe "the admin dashboard" do
               it "T-DUP-1 (sunny): No longer shows a \"Member roster\" button" do
                    get admin_dashboard_path

                    expect(response).to have_http_status(:ok)
                    expect(button_labels).not_to include("Member roster")
                    expect(response.body).not_to include("Member roster")
               end

               it "T-DUP-2 (sunny): Still shows the \"Manage members\" button, pointing to the " \
                  "roster" do
                    get admin_dashboard_path

                    manage = dashboard_buttons.find { |link| link.text.strip == "Manage members" }
                    expect(manage).not_to be_nil
                    expect(manage["href"]).to eq(admin_roster_index_path)
               end

               it "T-DUP-3 (sunny): Has exactly one button to the roster page" do
                    get admin_dashboard_path

                    expect(roster_links.map { |link| link.text.strip }).to eq([ "Manage members" ])
               end

               it "T-DUP-4 (sunny): The Manage members tooltip covers search, editing, and " \
                  "attendance" do
                    get admin_dashboard_path

                    title = roster_links.first["title"]
                    expect(title).to include("Search, filter, and sort members")
                    expect(title).to include("add, edit, or delete")
                    expect(title).to include("attendance")
               end

               it "T-DUP-5 (sunny): Keeps the other dashboard buttons, in the same order" do
                    get admin_dashboard_path

                    expected = [ "Manage events", "Manage members", "Manage admin privileges",
                                 "Event summary" ]
                    expect(button_labels & expected).to eq(expected)
               end

               it "T-DUP-6 (rainy): Has no duplicate button labels or duplicate links" do
                    get admin_dashboard_path

                    expect(button_labels.uniq.size).to eq(button_labels.size)
                    hrefs = dashboard_buttons.map { |link| link["href"] }
                    expect(hrefs.uniq.size).to eq(hrefs.size)
               end
          end

          describe "member management through Manage members" do
               it "T-DUP-7 (sunny): Following Manage members opens the Member Roster with every " \
                  "member" do
                    get admin_dashboard_path
                    get roster_links.first["href"]

                    expect(response).to have_http_status(:ok)
                    expect(html.at_css("h1").text.strip).to eq("Member Roster")
                    expect(roster_last_names).to include("Adams", "Martinez")
               end

               it "T-DUP-8 (sunny): The roster reached from Manage members still offers Add, " \
                  "Edit, " \
                  "and Delete" do
                    get admin_roster_index_path

                    expect(html.at_css("a[href='#{new_admin_member_path}']")&.text&.strip)
                      .to eq("Add New Member")
                    expect(html.at_css("a[href='#{edit_admin_member_path(member)}']")).not_to be_nil
                    expect(html.css("form[action='#{admin_member_path(member)}']")).not_to be_empty
               end

               it "T-DUP-9 (sunny): Search still works on the roster" do
                    get admin_roster_index_path, params: { name: "Martinez" }

                    expect(roster_last_names).to eq([ "Martinez" ])
               end

               it "T-DUP-10 (sunny): A member's attendance page is still reachable from the " \
                  "roster" do
                    get admin_roster_index_path

                    expect(html.at_css("a[href='#{admin_roster_path(member)}']")).not_to be_nil
                    get admin_roster_path(member)
                    expect(response).to have_http_status(:ok)
               end

               it "T-DUP-11 (sunny): Adding a member still returns to the roster" do
                    post admin_members_path, params: {
                      member: { first_name: "Liam", last_name: "Okafor",
                                email: "liam.okafor@tamu.edu", classification: "Senior",
                                major: "CHEN" }
                    }

                    expect(response).to redirect_to(admin_roster_index_path)
                    expect(Member.find_by(email: "liam.okafor@tamu.edu")).not_to be_nil
               end
          end

          describe "the administrator guide (Help)" do
               it "T-DUP-12 (sunny): Tells admins to use Manage members to reach the roster" do
                    get help_guide_path("admin")

                    expect(response).to have_http_status(:ok)
                    expect(response.body)
                      .to include("choose <strong>Manage members</strong> to open the " \
                                  "Member Roster")
               end

               it "T-DUP-13 (rainy): No longer refers to a \"Member roster\" button" do
                    get help_guide_path("admin")

                    expect(response.body).not_to include("<strong>Member roster</strong>")
               end
          end
     end

     describe "access control is unchanged" do
          it "T-DUP-14 (rainy): A general member is still redirected away from the admin " \
             "dashboard" do
               sign_in_as(member)
               get admin_dashboard_path

               expect(response).to redirect_to(dashboard_path)
          end

          it "T-DUP-15 (rainy): A guest is still sent to the login page from the roster" do
               get admin_roster_index_path

               expect(response).to redirect_to(login_path)
          end
     end
end
