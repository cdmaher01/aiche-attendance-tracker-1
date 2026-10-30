require "rails_helper"

# US-13: As an admin, I want to be able to sort, search, and filter through the member table
# in the homepage, so that I can save time from having to do a manual search.
#
# Design: the member table is the admin roster (/admin/roster), linked from the admin dashboard.
# - Every column has a sort button. Names, email, and major sort A→Z; role sorts
#   Member → Admin → Officer → President; classification sorts Freshman → Sophomore → Junior →
#   Senior → Graduate. Blank values always go last.
# - Search is case-insensitive and matches first name, last name, full name, or email.
# - Majors are 4-letter codes (CHEN, BMEN, ...).
# - Each member's name links to their attendance page (/admin/roster/:id).
# - AC-13.1's "updated yearly" clause is out of scope for these tests.
# - AC-13.4: the scope document's member filters are taken to be Role and Major.
RSpec.describe "US-13 Admin roster search, sort, and filter", type: :request do
     let!(:admin) {
 add_member("Avery", "Adams", role: "President", classification: "Senior", major: "CHEN") }
     let!(:maya)  {
    add_member("Maya",  "Patel",    role: "Officer", classification: "Junior",    major: "CHEN") }
     let!(:ethan) {
    add_member("Ethan", "Nguyen",   role: "Officer", classification: "Sophomore", major: "BMEN") }
     let!(:sofia) {
    add_member("Sofia", "Martinez", role: "Member",  classification: "Freshman",  major: "CHEN") }
     let!(:liam)  {
    add_member("Liam",  "Okafor",   role: "Member",  classification: "Senior",    major: "CHEM") }
     let!(:zoe)   {
    add_member("Zoe",   "Brooks",   role: "Member") } # no classification or major on file
     let!(:riley) {
    add_member("Riley", "Ito",      role: "Admin",   classification: "Graduate",  major: "MEEN") }

     let(:everyone_by_last_name) { %w[Adams Brooks Ito Martinez Nguyen Okafor Patel] }

     # ---- helpers ----
     def add_member(first, last, role:, classification: nil, major: nil)
          Member.create!(first_name: first, last_name: last, email: "#{first}.#{last}@tamu.edu".downcase,
                         role:, classification:, major:)
     end

     def add_event(name, time, type: "General Meeting")
          Event.create!(event_name: name, event_time: time, event_type: type)
     end

     def check_in(member, event, role: member.role)
          Attendance.create!(member:, event:, role_at_check_in: role,
   time_of_check_in: event.event_time + 5.minutes)
     end

     def roster(**query)
          get admin_roster_index_path, params: query
     end

     def html = Nokogiri::HTML(response.body, nil, "UTF-8")
     def table_rows = html.css("table.roster-table tbody tr")
     def listed_last_names = table_rows.map { |row| row.at_css("td").text.strip }
     def option_texts(name) = html.css("select[name='#{name}'] option").map { |o| o.text.strip }
     def selected_option(name) = html.at_css("select[name='#{name}'] option[selected]")&.text&.strip
     def empty_state? = !html.at_css("#no-members").nil?
     def member_count = html.at_css("#member-count")&.text&.strip
     def sort_link(column)
          html.at_css("table.roster-table thead a.sort-link[data-sort='#{column}']")
     end
     def aria_sort(column) = sort_link(column)&.ancestors("th")&.first&.[]("aria-sort")
     def attendance_rows = html.css("table.attendance-table tbody tr")
     def attendance_event_names = attendance_rows.map { |row| row.at_css("td").text.strip }

     def row_cells(last_name)
          row = table_rows.find { |r| r.at_css("td").text.strip == last_name }
          row&.css("td")&.map { |td| td.text.strip }
     end

     context "when signed in as an administrator" do
          before { sign_in_as(admin) }

          describe "AC-13.1 [1]" do
               it "T-US13-1 (sunny): The admin dashboard links to the member roster" do
                    get admin_dashboard_path

                    expect(html.at_css("a[href='#{admin_roster_index_path}']")&.text).to include("Member roster")
               end

               it "T-US13-2 (sunny): The roster shows a member/officer table with a sort button on every column" do
                    roster
                    headers = html.css("table.roster-table thead th").first(6).map { |th|
             th.text.gsub(/[▲▼]/, "").strip }

                    expect(headers).to eq([ "Last name", "First name", "Email", "Role", "Major",
            "Classification" ])
                    expect(html.css("table.roster-table thead a.sort-link").size).to eq(6)
               end

               it "T-US13-3 (sunny): All members and officers are listed, and the member count matches" do
                    roster

                    expect(listed_last_names).to eq(everyone_by_last_name)
                    expect(member_count).to eq("7")
               end

               it "T-US13-4 (sunny): Each row shows the member's name, email, role, major, and classification" do
                    roster

                    expect(row_cells("Patel").first(6)).to eq([ "Patel", "Maya", "maya.patel@tamu.edu",
            "Officer", "CHEN", "Junior" ])
               end

               it "T-US13-5 (rainy): A missing major or classification is shown as \"—\" instead of a blank cell" do
                    roster

                    expect(row_cells("Brooks").first(6)).to eq([ "Brooks", "Zoe", "zoe.brooks@tamu.edu",
            "Member", "—", "—" ])
               end

               it "T-US13-6 (rainy): With only the admin in the system, the table still renders with one row" do
                    Member.where.not(id: admin.id).delete_all
                    roster

                    expect(listed_last_names).to eq([ "Adams" ])
                    expect(empty_state?).to be(false)
               end

               it "T-US13-7 (rainy): HTML in a member's name is escaped and shown as text" do
                    add_member("<b>Bold</b>", "Html", role: "Member")
                    roster

                    expect(response.body).not_to include("<b>Bold</b>")
                    expect(response.body).to include("&lt;b&gt;Bold&lt;/b&gt;")
               end
          end

          describe "AC-13.2 [1]" do
               it "T-US13-8 (sunny): The roster has a search bar" do
                    roster

                    expect(html.at_css("form#roster-filters input[type='search'][name='name']")).not_to be_nil
               end

               it "T-US13-9 (sunny): Searching a first name in lowercase finds the member" do
                    roster(name: "maya")
                    expect(listed_last_names).to eq([ "Patel" ])
               end

               it "T-US13-10 (sunny): Searching a last name in capitals finds the member" do
                    roster(name: "PATEL")
                    expect(listed_last_names).to eq([ "Patel" ])
               end

               it "T-US13-11 (sunny): Search matches part of a name in mixed case" do
                    roster(name: "pAt")
                    expect(listed_last_names).to eq([ "Patel" ])
               end

               it "T-US13-12 (sunny): Searching a full name finds the member, ignoring case" do
                    roster(name: "maya PATEL")
                    expect(listed_last_names).to eq([ "Patel" ])
               end

               it "T-US13-13 (sunny): Searching an email finds the member, ignoring case" do
                    roster(name: "ETHAN.NGUYEN@")
                    expect(listed_last_names).to eq([ "Nguyen" ])
               end

               it "T-US13-14 (sunny): Spaces around the search term are ignored" do
                    roster(name: "   okafor   ")
                    expect(listed_last_names).to eq([ "Okafor" ])
               end

               it "T-US13-15 (sunny): The search term stays in the search bar after searching" do
                    roster(name: "Maya")
                    expect(html.at_css("input[name='name']")["value"]).to eq("Maya")
               end

               it "T-US13-16 (rainy): A search with no matches shows an empty-state message and a count of 0" do
                    roster(name: "Nobody Here")

                    expect(response).to have_http_status(:ok)
                    expect(table_rows).to be_empty
                    expect(empty_state?).to be(true)
                    expect(member_count).to eq("0")
               end

               it "T-US13-17 (rainy): A blank (spaces-only) search shows all members" do
                    roster(name: "    ")
                    expect(listed_last_names).to eq(everyone_by_last_name)
               end

               it "T-US13-18 (rainy): % and _ are searched literally, not as wildcards" do
                    roster(name: "%")
                    expect(empty_state?).to be(true)

                    roster(name: "_")
                    expect(empty_state?).to be(true)
               end

               it "T-US13-19 (rainy): A SQL-injection search returns no rows and leaves the members table unchanged" do
                    roster(name: "' OR '1'='1")

                    expect(response).to have_http_status(:ok)
                    expect(empty_state?).to be(true)
                    expect(Member.count).to eq(7)
               end

               it "T-US13-20 (rainy): A malformed (array) search parameter is ignored and all members are shown" do
                    get admin_roster_index_path, params: { name: [ "Patel" ] }

                    expect(response).to have_http_status(:ok)
                    expect(listed_last_names).to eq(everyone_by_last_name)
               end
          end

          describe "AC-13.3 [1]" do
               it "T-US13-21 (sunny): The classification dropdown lists \"All classifications\" plus Freshman through Graduate" do
                    roster
                    expect(option_texts("classification"))
                      .to eq([ "All classifications", "Freshman", "Sophomore", "Junior", "Senior",
      "Graduate" ])
               end

               it "T-US13-22 (sunny): Filtering by one classification returns only matching members" do
                    roster(classification: "Junior")
                    expect(listed_last_names).to eq([ "Patel" ])
               end

               it "T-US13-23 (sunny): Filtering by Senior returns every senior, officers included" do
                    roster(classification: "Senior")
                    expect(listed_last_names).to eq(%w[Adams Okafor])
               end

               it "T-US13-24 (sunny): The classification filter combines with search" do
                    roster(classification: "Senior", name: "liam")
                    expect(listed_last_names).to eq([ "Okafor" ])
               end

               it "T-US13-25 (sunny): The chosen classification stays selected after filtering" do
                    roster(classification: "Junior")
                    expect(selected_option("classification")).to eq("Junior")
               end

               it "T-US13-26 (rainy): A blank classification shows all members, including unclassified ones" do
                    roster(classification: "")
                    expect(listed_last_names).to eq(everyone_by_last_name)
               end

               it "T-US13-27 (rainy): An unknown classification in the URL returns HTTP 200 with the empty-state message" do
                    roster(classification: "Wizard")

                    expect(response).to have_http_status(:ok)
                    expect(empty_state?).to be(true)
               end

               it "T-US13-28 (rainy): Classification matching ignores letter case" do
                    roster(classification: "junior")
                    expect(listed_last_names).to eq([ "Patel" ])
               end
          end

          describe "AC-13.4 [1]" do
               it "T-US13-29 (sunny): The role dropdown lists roles in order Member, Admin, Officer, President" do
                    roster
                    expect(option_texts("role")).to eq([ "All roles", "Member", "Admin", "Officer",
         "President" ])
               end

               it "T-US13-30 (sunny): The major dropdown lists the 4-letter major codes on file, A→Z" do
                    roster
                    expect(option_texts("major")).to eq([ "All majors", "BMEN", "CHEM", "CHEN",
"MEEN" ])
               end

               it "T-US13-31 (sunny): Filtering by Officer returns only officers" do
                    roster(role: "Officer")
                    expect(listed_last_names).to eq(%w[Nguyen Patel])
               end

               it "T-US13-32 (sunny): Filtering by Admin returns only members with the Admin role" do
                    roster(role: "Admin")
                    expect(listed_last_names).to eq([ "Ito" ])
               end

               it "T-US13-33 (sunny): Filtering by major code returns only members in that major" do
                    roster(major: "CHEN")
                    expect(listed_last_names).to eq(%w[Adams Martinez Patel])
               end

               it "T-US13-34 (sunny): Role, major, classification, and search filters combine" do
                    roster(role: "Member", major: "CHEN", classification: "Freshman", name: "sofia")
                    expect(listed_last_names).to eq([ "Martinez" ])
               end

               it "T-US13-35 (sunny): The member count updates with the filter, and \"Clear\" resets all filters" do
                    roster(role: "Officer")

                    expect(member_count).to eq("2")
                    expect(selected_option("role")).to eq("Officer")
                    expect(html.at_css("a#clear-filters")["href"]).to eq(admin_roster_index_path)
               end

               it "T-US13-36 (rainy): Major filtering ignores letter case" do
                    roster(major: "chen")
                    expect(listed_last_names).to eq(%w[Adams Martinez Patel])
               end

               it "T-US13-37 (rainy): Role filtering ignores letter case" do
                    roster(role: "officer")
                    expect(listed_last_names).to eq(%w[Nguyen Patel])
               end

               it "T-US13-38 (rainy): An unknown role or major returns HTTP 200 with the empty-state message" do
                    roster(role: "Wizard")
                    expect(response).to have_http_status(:ok)
                    expect(empty_state?).to be(true)

                    roster(major: "ZZZZ")
                    expect(response).to have_http_status(:ok)
                    expect(empty_state?).to be(true)
               end

               it "T-US13-39 (rainy): Filters that match no one together show the empty-state message" do
                    roster(role: "Officer", classification: "Freshman")

                    expect(table_rows).to be_empty
                    expect(empty_state?).to be(true)
               end
          end

          describe "Sorting [1]" do
               it "T-US13-40 (sunny): The table is sorted by last name A→Z by default" do
                    roster
                    expect(listed_last_names).to eq(everyone_by_last_name)
                    expect(aria_sort("last_name")).to eq("ascending")
               end

               it "T-US13-41 (sunny): Sorting by last name descending reverses the order" do
                    roster(sort: "last_name", direction: "desc")
                    expect(listed_last_names).to eq(everyone_by_last_name.reverse)
               end

               it "T-US13-42 (sunny): Sorting by first name orders members A→Z by first name" do
                    roster(sort: "first_name")
                    expect(listed_last_names).to eq(%w[Adams Nguyen Okafor Patel Ito Martinez
Brooks])
               end

               it "T-US13-43 (sunny): Sorting by email orders members A→Z by email" do
                    roster(sort: "email")
                    expect(listed_last_names).to eq(%w[Adams Nguyen Okafor Patel Ito Martinez
Brooks])
               end

               it "T-US13-44 (sunny): Sorting by role orders Member → Admin → Officer → President" do
                    roster(sort: "role")
                    expect(listed_last_names).to eq(%w[Brooks Martinez Okafor Ito Nguyen Patel
Adams])
               end

               it "T-US13-45 (sunny): Sorting by role descending orders President → Officer → Admin → Member" do
                    roster(sort: "role", direction: "desc")
                    expect(listed_last_names).to eq(%w[Adams Nguyen Patel Ito Brooks Martinez
Okafor])
               end

               it "T-US13-46 (sunny): Sorting by classification orders Freshman → Sophomore → Junior → Senior → Graduate" do
                    roster(sort: "classification")
                    expect(listed_last_names).to eq(%w[Martinez Nguyen Patel Adams Okafor Ito
Brooks])
               end

               it "T-US13-47 (sunny): Sorting by classification descending orders Graduate → Freshman, blanks still last" do
                    roster(sort: "classification", direction: "desc")
                    expect(listed_last_names).to eq(%w[Ito Adams Okafor Patel Nguyen Martinez
Brooks])
               end

               it "T-US13-48 (sunny): Sorting by major orders codes A→Z, blanks last" do
                    roster(sort: "major")
                    expect(listed_last_names).to eq(%w[Nguyen Okafor Adams Martinez Patel Ito
Brooks])
               end

               it "T-US13-49 (sunny): Sorting by major descending orders codes Z→A, blanks still last" do
                    roster(sort: "major", direction: "desc")
                    expect(listed_last_names).to eq(%w[Ito Adams Martinez Patel Okafor Nguyen
Brooks])
               end

               it "T-US13-50 (sunny): A sort button flips direction when clicked again and keeps active filters" do
                    roster(classification: "Senior")
                    expect(sort_link("last_name")["href"]).to include("sort=last_name", "direction=desc",
            "classification=Senior")
                    expect(sort_link("role")["href"]).to include("sort=role", "direction=asc",
            "classification=Senior")

                    roster(sort: "last_name", direction: "desc")
                    expect(sort_link("last_name")["href"]).to include("direction=asc")
                    expect(aria_sort("last_name")).to eq("descending")
               end

               it "T-US13-51 (sunny): Sorting works together with search and filters" do
                    roster(name: "I", role: "Member", sort: "classification")
                    expect(listed_last_names).to eq(%w[Martinez Okafor])
               end

               it "T-US13-52 (rainy): Last-name sorting ignores capitalization" do
                    add_member("Dana", "adler", role: "Member")
                    roster(sort: "last_name")
                    expect(listed_last_names.first(3)).to eq(%w[Adams adler Brooks])
               end

               it "T-US13-53 (rainy): An invalid sort column falls back to the default sort by last name" do
                    roster(sort: "password")

                    expect(response).to have_http_status(:ok)
                    expect(listed_last_names).to eq(everyone_by_last_name)
               end

               it "T-US13-54 (rainy): SQL injected into the sort parameter is ignored and the table is unchanged" do
                    roster(sort: "last_name; DROP TABLE members;--")

                    expect(response).to have_http_status(:ok)
                    expect(listed_last_names).to eq(everyone_by_last_name)
                    expect(Member.count).to eq(7)
               end

               it "T-US13-55 (rainy): An invalid sort direction falls back to ascending" do
                    roster(sort: "last_name", direction: "sideways")
                    expect(listed_last_names).to eq(everyone_by_last_name)
               end

               it "T-US13-56 (rainy): A member with a role outside the standard list sorts after President" do
                    add_member("Tess", "Abbott", role: "Treasurer")
                    roster(sort: "role")
                    expect(listed_last_names.last(2)).to eq(%w[Adams Abbott])
               end
          end

          describe "Major codes [1]" do
               it "T-US13-57 (sunny): A 4-letter major code matches the major format and is accepted" do
                    expect(Member::MAJOR_FORMAT).to match("CHEN")
                    expect(Member.new(first_name: "A", last_name: "B", email: "ab@tamu.edu", role: "Member",
         major: "CHEN")).to be_valid
               end

               it "T-US13-58 (sunny): A major is saved in capitals, ignoring case and surrounding spaces" do
                    member = add_member("Case", "Test", role: "Member", major: "  chen ")
                    expect(member.reload.major).to eq("CHEN")
               end

               it "T-US13-59 (rainy): A spelled-out major is rejected with a clear error" do
                    member = Member.new(first_name: "A", last_name: "B", email: "ab@tamu.edu", role: "Member",
                                        major: "Chemical Engineering")

                    expect(member).not_to be_valid
                    expect(member.errors[:major]).to include("must be exactly 4 letters, like CHEN")
               end

               it "T-US13-60 (rainy): A major shorter or longer than 4 letters, or with digits or symbols, is rejected" do
                    %w[CHE CHENG CH3N CH-N].each do |code|
                         member = Member.new(first_name: "A", last_name: "B", email: "ab@tamu.edu",
            role: "Member", major: code)
                         expect(member).not_to be_valid, "expected #{code} to be rejected"
                    end
               end

               it "T-US13-61 (rainy): A blank major is allowed and stored as empty" do
                    member = add_member("Blank", "Major", role: "Member", major: "   ")
                    expect(member.reload.major).to be_nil
               end

               it "T-US13-62 (sunny): Seed members use 4-letter major codes" do
                    Member.delete_all
                    load Rails.root.join("db/seeds.rb")

                    expect(Member.where.not(major: nil).pluck(:major)).to all(match(/\A[A-Z]{4}\z/))
               end
          end

          describe "Attendance link [1]" do
               let!(:meeting)  {
 add_event("Fall General Meeting", Time.zone.local(2026, 9, 10, 18, 0)) }
               let!(:workshop) {
          add_event("Resume Workshop", Time.zone.local(2026, 9, 24, 17, 30),
      type: "Professional Development") }

               before do
                    check_in(maya, meeting)
                    check_in(maya, workshop)
                    check_in(sofia, meeting)
               end

               it "T-US13-63 (sunny): Each member's name in the roster links to their attendance page" do
                    roster
                    links = table_rows.find { |r|
             r.at_css("td").text.strip == "Patel" }.css("a").map { |a| a["href"] }

                    expect(links).to include(admin_roster_path(maya))
               end

               it "T-US13-64 (sunny): The attendance page shows the member's details and number of events attended" do
                    get admin_roster_path(maya)

                    expect(response).to have_http_status(:ok)
                    expect(html.at_css("h1").text).to include("Maya Patel")
                    expect(response.body).to include("maya.patel@tamu.edu", "Officer", "CHEN",
"Junior")
                    expect(html.at_css("#attendance-count").text.strip).to eq("2")
               end

               it "T-US13-65 (sunny): The attendance page lists each event attended, newest first, with date, role at check-in, and check-in time" do
                    get admin_roster_path(maya)

                    expect(attendance_event_names).to eq([ "Resume Workshop",
"Fall General Meeting" ])
                    cells = attendance_rows.first.css("td").map { |td| td.text.strip }
                    expect(cells).to eq([ "Resume Workshop", "Thu, Sep 24, 2026 · 5:30 PM", "Officer",
            "5:35 PM" ])
               end

               it "T-US13-66 (sunny): Each event on the attendance page links to that event's page" do
                    get admin_roster_path(maya)

                    expect(html.at_css("table.attendance-table a[href='#{event_path(workshop)}']")&.text).to eq("Resume Workshop")
               end

               it "T-US13-67 (sunny): The attendance page links back to the roster" do
                    get admin_roster_path(maya)

                    expect(html.at_css("a#back-to-roster")["href"]).to eq(admin_roster_index_path)
               end

               it "T-US13-68 (rainy): A member with no attendance sees an empty-state message and a count of 0" do
                    get admin_roster_path(liam)

                    expect(attendance_rows).to be_empty
                    expect(html.at_css("#no-attendance")).not_to be_nil
                    expect(html.at_css("#attendance-count").text.strip).to eq("0")
               end

               it "T-US13-69 (rainy): The attendance page only lists that member's own check-ins" do
                    get admin_roster_path(sofia)

                    expect(attendance_event_names).to eq([ "Fall General Meeting" ])
                    expect(response.body).not_to include("maya.patel@tamu.edu")
               end

               it "T-US13-70 (rainy): The role at check-in is kept even after the member's role changes" do
                    maya.update!(role: "Admin")
                    get admin_roster_path(maya)

                    expect(attendance_rows.map { |row|
       row.css("td")[2].text.strip }).to eq(%w[Officer Officer])
               end

               it "T-US13-71 (rainy): An unknown member id returns 404" do
                    get admin_roster_path(id: 0)

                    expect(response).to have_http_status(:not_found)
               end

               it "T-US13-72 (rainy): HTML in an event name is escaped on the attendance page" do
                    check_in(liam,
      add_event("<script>alert(1)</script>", Time.zone.local(2026, 9, 30, 12, 0)))
                    get admin_roster_path(liam)

                    expect(response.body).not_to include("<script>alert(1)</script>")
                    expect(response.body).to include("&lt;script&gt;alert(1)&lt;/script&gt;")
               end
          end
     end

     describe "Access control [1]" do
          it "T-US13-73 (rainy): A general member is redirected away from the roster" do
               sign_in_as(sofia)
               roster

               expect(response).to redirect_to(dashboard_path)
          end

          it "T-US13-74 (rainy): An officer without admin status is redirected away from the roster" do
               sign_in_as(maya)
               roster

               expect(response).to redirect_to(dashboard_path)
          end

          it "T-US13-75 (rainy): A non-admin cannot open another member's attendance page" do
               sign_in_as(sofia)
               get admin_roster_path(maya)

               expect(response).to redirect_to(dashboard_path)
          end

          it "T-US13-76 (rainy): A guest (not logged in) is redirected to the login page" do
               roster

               expect(response).to redirect_to(login_path)
          end
     end
end
