require "rails_helper"

# US-15: As an Admin, I want to view a total event summary for the year,
# so I can see attendance trends across each event.
#
# Design: admins open /admin/event_summary (linked from the admin dashboard).
# - "The year" is the school year, Aug 1 – Jul 31 (2026 = 2026–27). Admins can pick earlier years.
# - "Events held so far" are events whose start time has already passed; upcoming events are
#   not counted.
# - A check-in counts as officer attendance when the role at check-in was anything other than
#   "Member" (Officer, President, Treasurer, ...). Otherwise it is member attendance.
# - AC-15.2 bins events by the officers leading them (event_officers); an event with two officers is
#   listed under both. Events with no officer go in "No officer assigned".
# - AC-15.3 bins events by repeating series, which is the event type (General Meeting, Social, ...).
# - AC-15.4 / AC-15.5 are enforced on the Member model; blank values are still allowed.
#
# Time is frozen at Fri Oct 9, 2026 12:00 PM Central, inside the 2026–27 school year.
RSpec.describe "US-15 Total event summary", type: :request do
     include ActiveSupport::Testing::TimeHelpers

     around { |example| travel_to(Time.zone.local(2026, 10, 9, 12, 0)) { example.run } }

     let!(:admin) {
    add_member("Avery", "Adams", role: "President", classification: "Senior", major: "CHEN") }
     let!(:maya)  {
    add_member("Maya",  "Patel",    role: "Officer", classification: "Junior",    major: "CHEN") }
     let!(:ethan) {
    add_member("Ethan", "Nguyen",   role: "Officer", classification: "Sophomore", major: "BMEN") }
     let!(:sofia) { add_member("Sofia", "Martinez", classification: "Freshman", major: "CHEN") }
     let!(:liam)  { add_member("Liam",  "Okafor",   classification: "Senior",   major: "CHEM") }
     let!(:zoe)   { add_member("Zoe",   "Brooks") } # no classification or major on file

     # ---- helpers ----
     def add_member(first, last, role: "Member", classification: nil, major: nil)
          Member.create!(first_name: first, last_name: last,
                         email: "#{first}.#{last}@tamu.edu".downcase,
                         role:, classification:, major:)
     end

     def add_event(name, time, type, officers: [])
          Event.create!(event_name: name, event_time: time, event_type: type, officers:)
     end

     def check_in(event, member, role)
          Attendance.create!(event:, member:, role_at_time_of_check_in: role,
                             time_of_check_in: event.event_time)
     end

     def check_in_all(event, members_and_roles)
          members_and_roles.each { |member, role| check_in(event, member, role) }
     end

     # 2026–27 so far: 4 events held, 6 member + 5 officer check-ins = 11.
     # Plus one upcoming event and one event from 2025–26.
     def create_school_year_events
          fall_gm = add_event("Fall General Meeting", Time.zone.local(2026, 9, 3, 18),
                              "General Meeting", officers: [ admin, maya ])
          check_in_all(fall_gm, [ [ sofia, "Member" ], [ liam, "Member" ], [ maya, "Officer" ],
                                  [ admin, "President" ] ])

          workshop = add_event("Resume Workshop", Time.zone.local(2026, 9, 17, 17, 30),
                               "Professional Development", officers: [ maya ])
          check_in_all(workshop, [ [ sofia, "Member" ], [ ethan, "Officer" ] ])

          october_gm = add_event("October General Meeting", Time.zone.local(2026, 10, 1, 18),
                                 "General Meeting", officers: [ ethan ])
          check_in_all(october_gm, [ [ sofia, "Member" ], [ liam, "Member" ], [ zoe, "Member" ],
                                     [ ethan, "Treasurer" ], [ maya, "Vice President" ] ])

          # No officer and no check-ins
          add_event("Study Night", Time.zone.local(2026, 10, 5, 19), "Social")

          # Upcoming, so not counted yet
          add_event("Industry Networking Night", Time.zone.local(2026, 10, 20, 18, 30),
                    "Networking", officers: [ ethan ])

          # Last school year (2025–26)
          banquet = add_event("Spring Banquet", Time.zone.local(2026, 4, 10, 18), "Social",
                              officers: [ admin ])
          check_in_all(banquet, [ [ liam, "Member" ], [ admin, "President" ] ])
     end

     def summary(**query)
          get admin_event_summary_path, params: query
     end

     def html = Nokogiri::HTML(response.body, nil, "UTF-8")
     def stat(id) = html.at_css("##{id}")&.text&.strip
     def totals
          %w[events-held member-attendance officer-attendance total-attendance
average-attendance].map { |id|
 stat(id) }
     end
     def running_rows
          html.css("#running-summary tbody tr").map { |row| row.css("td").map { |td|
 td.text.strip } }
     end
     def running_event_names = running_rows.map { |cells| cells[1] }
     def group_nodes(section) = html.css("##{section} .summary-group")
     def group_names(section) = group_nodes(section).map { |node| node["data-group"] }
     def group_node(section, name) = group_nodes(section).find { |node| node["data-group"] == name }
     def group_stats(section, name)
          group_node(section, name).css("[data-stat]").to_h do |stat|
               [ stat["data-stat"], stat.text.strip ]
          end
     end
     def group_events(section, name)
          group_node(section, name).css("tbody tr td:nth-child(2)").map { |td| td.text.strip }
     end
     def year_options = html.css("select[name='year'] option").map { |option| option.text.strip }
     def selected_year = html.at_css("select[name='year'] option[selected]")&.text&.strip
     def no_events? = !html.at_css("#no-events").nil?
     def chart_events
          html.css("#attendance-chart li[data-event]").map { |item| item["data-event"] }
     end
     def chart_item(name)
          html.css("#attendance-chart li[data-event]").find { |item| item["data-event"] == name }
     end
     def bar_fraction(name) = chart_item(name).at_css(".bar-chart__bars")["data-fraction"]
     def attendee_list(name, list) = chart_item(name).at_css("[data-attendees='#{list}']")
     def attendees(name, list) = attendee_list(name, list).css("li").map { |li| li.text.squish }

     def build_member(**attributes)
          Member.new(first_name: "Test", last_name: "Case", email: "test.case@tamu.edu",
                     role: "Member", **attributes)
     end

     context "when signed in as an administrator" do
          before do
               create_school_year_events
               sign_in_as(admin)
          end

          describe "AC-15.1 [1]" do
               it "T-US15-1 (sunny): The admin dashboard links to the event summary page" do
                    get admin_dashboard_path

                    link = html.at_css("a[href='#{admin_event_summary_path}']")
                    expect(link&.text&.strip).to eq("Event summary")
               end

               it "T-US15-2 (sunny): The summary shows the current school year's events held, " \
                  "member, officer, and total attendance" do
                    summary

                    expect(response).to have_http_status(:ok)
                    expect(html.at_css("h1").text).to include("2026–27")
                    expect(totals).to eq(%w[4 6 5 11 2.8])
               end

               it "T-US15-3 (sunny): The running summary lists each held event in date order " \
                  "with running totals" do
                    summary

                    # Date, event, series | members, officers, total | running: events, members,
                    # officers, total
                    expect(running_rows).to eq([
                      [ "Sep 3, 2026", "Fall General Meeting", "General Meeting",
                        "2", "2", "4", "1", "2", "2", "4" ],
                      [ "Sep 17, 2026", "Resume Workshop", "Professional Development",
                        "1", "1", "2", "2", "3", "3", "6" ],
                      [ "Oct 1, 2026", "October General Meeting", "General Meeting",
                        "3", "2", "5", "3", "6", "5", "11" ],
                      [ "Oct 5, 2026", "Study Night", "Social",
                        "0", "0", "0", "4", "6", "5", "11" ]
                    ])
               end

               it "T-US15-4 (sunny): Officer titles like Treasurer or Vice President count as " \
                  "officer attendance" do
                    summary

                    october = running_rows.find { |cells| cells[1] == "October General Meeting" }
                    expect(october[3..5]).to eq(%w[3 2 5])
               end

               it "T-US15-5 (sunny): Each event name links to that event's page" do
                    summary

                    workshop = Event.find_by!(event_name: "Resume Workshop")
                    link = html.at_css("#running-summary a[href='#{event_path(workshop)}']")
                    expect(link&.text).to eq("Resume Workshop")
               end

               it "T-US15-6 (sunny): Choosing an earlier school year shows that year's events " \
                  "and totals" do
                    summary(year: "2025")

                    expect(html.at_css("h1").text).to include("2025–26")
                    expect(selected_year).to eq("2025–26")
                    expect(running_event_names).to eq([ "Spring Banquet" ])
                    expect(totals).to eq(%w[1 1 1 2 2])
               end

               it "T-US15-7 (sunny): The year dropdown lists every school year with events, " \
                  "newest first, with the current year selected" do
                    summary

                    expect(year_options).to eq([ "2026–27", "2025–26" ])
                    expect(selected_year).to eq("2026–27")
               end

               it "T-US15-8 (rainy): Upcoming events are not counted until they happen" do
                    summary

                    expect(running_event_names).not_to include("Industry Networking Night")
                    expect(stat("events-held")).to eq("4")
               end

               it "T-US15-9 (rainy): An event earlier today counts, but one later today does not" do
                    add_event("Morning Coffee Chat", Time.zone.local(2026, 10, 9, 9), "Social")
                    add_event("Evening Info Session", Time.zone.local(2026, 10, 9, 19), "Social")
                    summary

                    expect(running_event_names).to include("Morning Coffee Chat")
                    expect(running_event_names).not_to include("Evening Info Session")
                    expect(stat("events-held")).to eq("5")
               end

               it "T-US15-10 (rainy): An event on July 31 belongs to the previous school year " \
                  "and one on August 1 to the new one" do
                    add_event("Summer Send-off", Time.zone.local(2026, 7, 31, 23, 30), "Social")
                    add_event("Welcome Back Mixer", Time.zone.local(2026, 8, 1, 0, 0), "Social")

                    summary
                    expect(running_event_names).to include("Welcome Back Mixer")
                    expect(running_event_names).not_to include("Summer Send-off")

                    summary(year: "2025")
                    expect(running_event_names).to eq([ "Spring Banquet", "Summer Send-off" ])
               end

               it "T-US15-11 (rainy): A held event with no check-ins is listed with zeros" do
                    summary

                    expect(running_rows.last.take(6))
                      .to eq([ "Oct 5, 2026", "Study Night", "Social", "0", "0", "0" ])
               end

               it "T-US15-12 (rainy): A role at check-in of lowercase \"member\" still counts as " \
                  "member attendance" do
                    lab_tour = add_event("Lab Tour", Time.zone.local(2026, 10, 7, 15),
         "Professional Development")
                    check_in(lab_tour, zoe, "member")
                    summary

                    expect(running_rows.find { |cells|
 cells[1] == "Lab Tour" }[3..5]).to eq(%w[1 0 1])
               end

               it "T-US15-13 (rainy): With no events held this year, totals are 0 and an " \
                  "empty-state message is shown" do
                    Event.delete_all
                    summary

                    expect(response).to have_http_status(:ok)
                    expect(totals).to eq(%w[0 0 0 0 0])
                    expect(no_events?).to be(true)
                    expect(html.at_css("#running-summary, #by-officer, #by-series")).to be_nil
                    expect(year_options).to eq([ "2026–27" ])
               end

               it "T-US15-14 (rainy): A school year with only upcoming events shows the " \
                  "empty-state message" do
                    Event.delete_all
                    add_event("Industry Networking Night", Time.zone.local(2026, 10, 20, 18, 30),
      "Networking")
                    summary

                    expect(no_events?).to be(true)
                    expect(stat("events-held")).to eq("0")
               end

               it "T-US15-15 (rainy): An unknown, future, or malformed year falls back to the " \
                  "current school year" do
                    [ "1999", "2030", "abc", "2026; DROP TABLE events" ].each do |year|
                         summary(year:)

                         expect(response).to have_http_status(:ok)
                         expect(selected_year).to eq("2026–27")
                         expect(stat("events-held")).to eq("4")
                    end

                    get admin_event_summary_path, params: { year: [ "2025" ] }
                    expect(response).to have_http_status(:ok)
                    expect(selected_year).to eq("2026–27")
                    expect(Event.count).to eq(6)
               end

               it "T-US15-16 (rainy): HTML in an event name is escaped and shown as text" do
                    add_event("<b>Bold</b> Night", Time.zone.local(2026, 10, 8, 18), "Social")
                    summary

                    expect(response.body).not_to include("<b>Bold</b>")
                    expect(response.body).to include("&lt;b&gt;Bold&lt;/b&gt; Night")
               end

               it "T-US15-45 (sunny): An attendance bar chart shows a Members/Officers legend " \
                  "and one bar per held event in date order" do
                    summary

                    expect(html.css("#attendance-chart .chart-legend li").map { |li|
             li.text.strip }).to eq(%w[Members Officers])
                    expect(chart_events).to eq([ "Fall General Meeting", "Resume Workshop",
            "October General Meeting", "Study Night" ])
               end

               it "T-US15-46 (sunny): Bars are scaled to the busiest event and split into member " \
                  "and officer segments" do
                    summary

                    names = [ "Fall General Meeting", "Resume Workshop", "October General Meeting",
                              "Study Night" ]
                    expect(names.map { |name| bar_fraction(name) }).to eq(%w[0.8 0.4 1.0 0])
                    october = chart_item("October General Meeting")
                    members_style = october.at_css(".bar-chart__segment--members")["style"]
                    officers_style = october.at_css(".bar-chart__segment--officers")["style"]
                    expect(members_style).to include("flex-grow: 3")
                    expect(officers_style).to include("flex-grow: 2")
                    expect(october.at_css(".bar-chart__value").text.strip).to eq("5")
               end

               it "T-US15-47 (sunny): Hovering a bar segment names the event and its member or " \
                  "officer count" do
                    summary

                    segments = chart_item("October General Meeting").css(".bar-chart__segment")
                    expect(segments.map { |segment| segment["title"] }).to eq([
                      "October General Meeting: 3 members",
                      "October General Meeting: 2 officers"
                    ])
               end

               it "T-US15-48 (sunny): Clicking an event shows attendance by name, with members " \
                  "and officers listed separately by last name" do
                    summary
                    october = chart_item("October General Meeting")

                    expect(october.at_css("details > summary")).not_to be_nil
                    expect(october.css("[data-attendees] h3").map { |h3|
             h3.text.strip }).to eq([ "Members (3)", "Officers (2)" ])
                    expect(attendees("October General Meeting",
            "members")).to eq([ "Zoe Brooks", "Sofia Martinez", "Liam Okafor" ])
                    expect(attendees("October General Meeting", "officers"))
                      .to eq([ "Ethan Nguyen (Treasurer)", "Maya Patel (Vice President)" ])
               end

               it "T-US15-49 (rainy): An event with no check-ins shows an empty bar and a \"No " \
                  "one checked in\" message when opened" do
                    summary
                    study_night = chart_item("Study Night")

                    expect(bar_fraction("Study Night")).to eq("0")
                    expect(study_night.css(".bar-chart__segment")).to be_empty
                    empty_message = study_night.at_css(".attendee-list").text
                    expect(empty_message).to include("No one checked in to this event.")
               end

               it "T-US15-50 (rainy): An event with only members or only officers shows \"None\" " \
                  "for the empty list" do
                    check_in(
         add_event("Lab Tour", Time.zone.local(2026, 10, 7, 15),
   "Professional Development"), zoe, "Member")
                    check_in(
            add_event("Officer Planning", Time.zone.local(2026, 10, 8, 17),
      "Officer Meeting"), maya, "Officer")
                    summary

                    expect(attendee_list("Lab Tour", "officers").text).to include("None")
                    expect(attendee_list("Officer Planning", "members").text).to include("None")
                    expect(attendees("Officer Planning",
"officers")).to eq([ "Maya Patel (Officer)" ])
               end

               it "T-US15-51 (rainy): When no held event has any check-ins, every bar is empty " \
                  "instead of erroring" do
                    Attendance.delete_all
                    summary

                    expect(response).to have_http_status(:ok)
                    expect(chart_events.map { |name| bar_fraction(name) }.uniq).to eq([ "0" ])
               end

               it "T-US15-52 (rainy): The chart is not shown when no events have been held" do
                    Event.delete_all
                    summary

                    expect(html.at_css("#attendance-chart")).to be_nil
               end

               it "T-US15-53 (rainy): HTML in an attendee's name is escaped in the attendance " \
                  "list" do
                    sneaky = add_member("<i>Ivy</i>", "Hart")
                    check_in(Event.find_by!(event_name: "Study Night"), sneaky, "Member")
                    summary

                    expect(attendees("Study Night", "members")).to eq([ "<i>Ivy</i> Hart" ])
                    expect(response.body).not_to include("<i>Ivy</i>")
               end
          end

          describe "AC-15.2 [1]" do
               it "T-US15-17 (sunny): Events are grouped by the officer leading them, sorted by " \
                  "name, with unassigned events last" do
                    summary

                    expect(group_names("by-officer"))
                      .to eq([ "Avery Adams", "Ethan Nguyen", "Maya Patel", "No officer assigned" ])
               end

               it "T-US15-18 (sunny): Each officer's group lists that officer's held events in " \
                  "date order" do
                    summary

                    expect(group_events("by-officer",
            "Maya Patel")).to eq([ "Fall General Meeting", "Resume Workshop" ])
                    expect(group_events("by-officer",
   "Ethan Nguyen")).to eq([ "October General Meeting" ])
               end

               it "T-US15-19 (sunny): Each officer's group shows its event count, member, " \
                  "officer, total, and average attendance" do
                    summary

                    expect(group_stats("by-officer", "Maya Patel"))
                      .to eq("events" => "2", "members" => "3", "officers" => "3", "total" => "6",
            "average" => "3")
                    expect(group_stats("by-officer", "Ethan Nguyen"))
                      .to eq("events" => "1", "members" => "3", "officers" => "2", "total" => "5",
            "average" => "5")
               end

               it "T-US15-20 (sunny): An event led by two officers is listed under both, so " \
                  "group totals can exceed the yearly total" do
                    summary

                    expect(group_events("by-officer",
"Avery Adams")).to eq([ "Fall General Meeting" ])
                    expect(group_events("by-officer",
"Maya Patel")).to include("Fall General Meeting")

                    officer_group_total = group_names("by-officer").sum { |name|
             group_stats("by-officer", name)["total"].to_i }
                    expect(officer_group_total).to be > stat("total-attendance").to_i
               end

               it "T-US15-21 (rainy): Events with no officer assigned are grouped under \"No " \
                  "officer assigned\"" do
                    summary

                    expect(group_events("by-officer",
"No officer assigned")).to eq([ "Study Night" ])
                    expect(group_stats("by-officer", "No officer assigned")["total"]).to eq("0")
               end

               it "T-US15-22 (rainy): An officer whose only event is upcoming has no group yet" do
                    Event.find_by!(event_name: "October General Meeting").destroy!
                    summary

                    expect(group_names("by-officer")).not_to include("Ethan Nguyen")
               end

               it "T-US15-23 (rainy): The \"No officer assigned\" group is left out when every " \
                  "event has an officer" do
                    Event.find_by!(event_name: "Study Night").destroy!
                    summary

                    expect(group_names("by-officer")).to eq([ "Avery Adams", "Ethan Nguyen",
   "Maya Patel" ])
               end
          end

          describe "AC-15.3 [1]" do
               it "T-US15-24 (sunny): Events are grouped by repeating series (event type), " \
                  "sorted by name" do
                    summary

                    expect(group_names("by-series"))
                      .to eq([ "General Meeting", "Professional Development", "Social" ])
               end

               it "T-US15-25 (sunny): Each series lists its held events in date order" do
                    summary

                    expect(group_events("by-series",
            "General Meeting")).to eq([ "Fall General Meeting", "October General Meeting" ])
               end

               it "T-US15-26 (sunny): Each series shows its event count, member, officer, total, " \
                  "and average attendance" do
                    summary

                    expect(group_stats("by-series", "General Meeting"))
                      .to eq("events" => "2", "members" => "5", "officers" => "4", "total" => "9",
            "average" => "4.5")
                    expect(group_stats("by-series", "Professional Development"))
                      .to eq("events" => "1", "members" => "1", "officers" => "1", "total" => "2",
            "average" => "2")
               end

               it "T-US15-27 (rainy): A series with only upcoming events is not listed" do
                    summary

                    expect(group_names("by-series")).not_to include("Networking")
               end

               it "T-US15-28 (rainy): Past-year events are not mixed into this year's series" do
                    summary

                    expect(group_events("by-series", "Social")).to eq([ "Study Night" ])
               end
          end
     end

     describe "AC-15.4 [1]" do
          it "T-US15-29 (sunny): Every school-year classification is accepted" do
               Member::CLASSIFICATIONS.each do |classification|
                    expect(build_member(classification:)).to be_valid
               end
          end

          it "T-US15-30 (sunny): Classification is saved in standard form, ignoring case and " \
             "spaces" do
               member = add_member("Nia", "Reed", classification: "  junior ")

               expect(member.reload.classification).to eq("Junior")
          end

          it "T-US15-31 (rainy): An unknown classification is rejected with a clear error" do
               member = build_member(classification: "Wizard")

               expect(member).not_to be_valid
               expect(member.errors[:classification])
                 .to eq([ "must be one of: Freshman, Sophomore, Junior, Senior, Graduate" ])
          end

          it "T-US15-32 (rainy): Abbreviations and misspellings are rejected" do
               [ "Fr", "Senoir", "5th year" ].each do |classification|
                    expect(build_member(classification:)).not_to be_valid
               end
          end

          it "T-US15-33 (rainy): Changing a member to an invalid classification is refused and " \
             "the saved value is kept" do
               expect(liam.update(classification: "Wizard")).to be(false)
               expect(liam.reload.classification).to eq("Senior")
          end

          it "T-US15-34 (rainy): A blank classification is allowed and stored as empty" do
               expect(add_member("Nia", "Reed",
classification: "   ").reload.classification).to be_nil
          end
     end

     describe "AC-15.5 [1]" do
          it "T-US15-35 (sunny): A 4-letter major code is accepted" do
               %w[CHEN MEEN BMEN CHEM].each do |major|
                    expect(build_member(major:)).to be_valid
               end
          end

          it "T-US15-36 (sunny): Major is saved in capitals, ignoring case and spaces" do
               expect(add_member("Nia", "Reed", major: " chen ").reload.major).to eq("CHEN")
          end

          it "T-US15-37 (rainy): A major shorter or longer than 4 letters is rejected with a " \
             "clear error" do
               [ "CHE", "CHENG", "Chemical Engineering" ].each do |major|
                    member = build_member(major:)

                    expect(member).not_to be_valid
                    expect(member.errors[:major]).to eq([ "must be exactly 4 letters, like CHEN" ])
               end
          end

          it "T-US15-38 (rainy): A 4-character major with digits, spaces, or symbols is rejected" do
               [ "CH3N", "CH-N", "C EN" ].each do |major|
                    expect(build_member(major:)).not_to be_valid
               end
          end

          it "T-US15-39 (rainy): Changing a member to an invalid major is refused and the saved " \
             "value is kept" do
               expect(sofia.update(major: "Chemical Engineering")).to be(false)
               expect(sofia.reload.major).to eq("CHEN")
          end

          it "T-US15-40 (rainy): A blank major is allowed and stored as empty" do
               expect(add_member("Nia", "Reed", major: "").reload.major).to be_nil
          end

          it "T-US15-41 (sunny): Seed members follow the classification and major rules" do
               Rails.application.load_seed
               seeded = Member.where("email LIKE ?", "%@example.com")

               expect(seeded.count).to eq(4)
               expect(seeded.to_a).to all(be_valid)
               expect(seeded.pluck(:major).uniq).to eq([ "CHEN" ])
          end
     end

     describe "Access control" do
          it "T-US15-42 (rainy): A general member is redirected away from the event summary" do
               sign_in_as(sofia)
               summary

               expect(response).to redirect_to(dashboard_path)
          end

          it "T-US15-43 (rainy): An officer without admin status is redirected away from the " \
             "event summary" do
               sign_in_as(maya)
               summary

               expect(response).to redirect_to(dashboard_path)
          end

          it "T-US15-44 (rainy): A guest (not logged in) is redirected to the login page" do
               summary

               expect(response).to redirect_to(login_path)
          end
     end
end
