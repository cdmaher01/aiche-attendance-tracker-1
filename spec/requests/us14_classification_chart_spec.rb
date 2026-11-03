require "rails_helper"

# US-14: As an admin, I want to create a graphical breakdown of event attendance,
# so I can see how participation varies across the chapter.
#
# AC-14.1: Given that I'm viewing an event summary, I can view a chart (e.g., pie or bar)
# showing attendance grouped by classification (freshman, sophomore, junior, senior).
#
# Design (work done for US-14):
# - The Event summary page (/admin/event_summary, US-15) gets an "Attendance by classification"
#   bar chart for the chosen school year, plus a table view of the same numbers.
# - Each event's drill-down in the attendance chart also lists that event's attendance by
#   classification, so a single event's summary has its own breakdown.
# - Every check-in counts (members and officers alike), grouped by the member's classification
#   on file. Freshman–Senior are always charted; Graduate and "Not listed" (no or unrecognized
#   classification) appear only when someone in them attended, so the bars always add up to
#   the page's total attendance.
# - Bars are scaled to the largest group; each bar shows its count and share of check-ins.
#
# Time is frozen at Fri Oct 9, 2026 12:00 PM Central, inside the 2026–27 school year.
RSpec.describe "US-14 Attendance by classification chart", type: :request do
     include ActiveSupport::Testing::TimeHelpers

     around { |example| travel_to(Time.zone.local(2026, 10, 9, 12, 0)) { example.run } }

     let!(:admin) { add_member("Avery", "Adams", role: "President", classification: "Senior") }
     let!(:maya)  { add_member("Maya",  "Patel",    role: "Officer", classification: "Junior") }
     let!(:ethan) { add_member("Ethan", "Nguyen",   role: "Officer", classification: "Sophomore") }
     let!(:sofia) { add_member("Sofia", "Martinez", classification: "Freshman") }
     let!(:liam)  { add_member("Liam",  "Okafor",   classification: "Senior") }
     let!(:zoe)   { add_member("Zoe",   "Brooks") } # no classification on file

     # ---- helpers ----
     def add_member(first, last, role: "Member", classification: nil)
          Member.create!(first_name: first, last_name: last,
                         email: "#{first}.#{last}@tamu.edu".downcase, role:, classification:)
     end

     def add_event(name, time, type = "General Meeting", officers: [])
          Event.create!(event_name: name, event_time: time, event_type: type, officers:)
     end

     def check_in(event, member, role = "Member")
          Attendance.create!(event:, member:, role_at_time_of_check_in: role,
                             time_of_check_in: event.event_time)
     end

     # 2026–27 so far: Freshman 3, Sophomore 2, Junior 2, Senior 3, Not listed 1 = 11 check-ins.
     # Plus one upcoming event (with a check-in) and one 2025–26 event.
     def create_school_year_events
          fall_gm = add_event("Fall General Meeting", Time.zone.local(2026, 9, 3, 18),
                              officers: [ admin, maya ])
          [ [ sofia, "Member" ], [ liam, "Member" ], [ maya, "Officer" ],
            [ admin, "President" ] ].each { |member, role| check_in(fall_gm, member, role) }

          workshop = add_event("Resume Workshop", Time.zone.local(2026, 9, 17, 17, 30),
                               "Professional Development", officers: [ maya ])
          check_in(workshop, sofia)
          check_in(workshop, ethan, "Officer")

          october_gm = add_event("October General Meeting", Time.zone.local(2026, 10, 1, 18),
                                 officers: [ ethan ])
          [ [ sofia, "Member" ], [ liam, "Member" ], [ zoe, "Member" ], [ ethan, "Treasurer" ],
            [ maya, "Vice President" ] ].each { |member, role| check_in(october_gm, member, role) }

          add_event("Study Night", Time.zone.local(2026, 10, 5, 19), "Social") # no check-ins

          networking = add_event("Industry Networking Night", Time.zone.local(2026, 10, 20, 18),
                                 "Networking", officers: [ ethan ])
          check_in(networking, sofia) # upcoming, so not counted

          banquet = add_event("Spring Banquet", Time.zone.local(2026, 4, 10, 18), "Social",
                              officers: [ admin ])
          check_in(banquet, liam)
          check_in(banquet, admin, "President")
     end

     def summary(**query) = get(admin_event_summary_path, params: query)
     def html = Nokogiri::HTML(response.body, nil, "UTF-8")
     def chart = html.at_css("#classification-chart")
     def bars = chart.css(".class-chart__row")
     def bar_names = bars.map { |bar| bar["data-classification"] }
     def bar(name) = bars.find { |node| node["data-classification"] == name }
     def bar_value(name) = bar(name).at_css(".class-chart__value").text.squish
     def bar_fraction(name) = bar(name).at_css(".class-chart__bar")["data-fraction"]
     def bar_counts
          bars.to_h do |node|
               [ node["data-classification"], node.at_css(".class-chart__value").text[/\d+/] ]
          end
     end
     def table_rows
          chart.css("#classification-table tbody tr").map do |row|
               row.css("th, td").map { |cell| cell.text.strip }
          end
     end
     def total_attendance = html.at_css("#total-attendance").text.strip
     def drill_down(event_name)
          items = html.css("#attendance-chart li[data-event]")
          item = items.find { |node| node["data-event"] == event_name }
          item.at_css("[data-breakdown='classification']")
     end
     def drill_down_counts(event_name)
          drill_down(event_name).css("li").map { |li| li.text.squish }
     end

     context "when signed in as an administrator" do
          before do
               create_school_year_events
               sign_in_as(admin)
          end

          describe "AC-14.1 [1]: the chart is shown on the event summary" do
               it "T-US14-1 (sunny): The event summary shows an \"Attendance by classification\" " \
                  "chart" do
                    summary

                    expect(response).to have_http_status(:ok)
                    expect(chart).not_to be_nil
                    expect(chart.at_css("h2").text.strip).to eq("Attendance by classification")
               end

               it "T-US14-2 (sunny): The chart has one bar per classification, Freshman through " \
                  "Senior in school-year order" do
                    summary

                    expect(bar_names)
                      .to eq([ "Freshman", "Sophomore", "Junior", "Senior", "Not listed" ])
               end

               it "T-US14-3 (sunny): Each bar shows its check-in count and share of all " \
                  "check-ins" do
                    summary

                    expect(bar_value("Freshman")).to eq("3 (27.3%)")
                    expect(bar_value("Sophomore")).to eq("2 (18.2%)")
                    expect(bar_value("Junior")).to eq("2 (18.2%)")
                    expect(bar_value("Senior")).to eq("3 (27.3%)")
                    expect(bar_value("Not listed")).to eq("1 (9.1%)")
               end

               it "T-US14-4 (sunny): Officer check-ins are included under the officer's " \
                  "classification" do
                    summary

                    # Ethan (Sophomore officer) and Maya (Junior officer) are the only
                    # sophomore/junior attendees.
                    expect(bar_counts.slice("Sophomore", "Junior"))
                      .to eq("Sophomore" => "2", "Junior" => "2")
               end

               it "T-US14-5 (sunny): The bars add up to the page's total attendance" do
                    summary

                    expect(bar_counts.values.sum(&:to_i).to_s).to eq(total_attendance)
                    expect(total_attendance).to eq("11")
               end

               it "T-US14-6 (sunny): Bars are scaled to the largest classification" do
                    summary

                    expect(%w[Freshman Sophomore Junior Senior].map { |name| bar_fraction(name) })
                      .to eq(%w[1.0 0.6667 0.6667 1.0])
                    expect(bar_fraction("Not listed")).to eq("0.3333")
                    expect(bar("Freshman").at_css(".class-chart__bar")["style"])
                      .to include("* 1.0)")
               end

               it "T-US14-7 (sunny): Hovering a bar names the classification, check-ins, " \
                  "members, " \
                  "and share" do
                    summary

                    expect(bar("Freshman")["title"])
                      .to eq("Freshman: 3 check-ins from 1 member (27.3%)")
                    expect(bar("Senior")["title"])
                      .to eq("Senior: 3 check-ins from 2 members (27.3%)")
                    expect(bar("Not listed")["title"])
                      .to eq("Not listed: 1 check-in from 1 member (9.1%)")
               end

               it "T-US14-8 (sunny): A table view lists check-ins, distinct members, and share " \
                  "for " \
                  "each classification" do
                    summary

                    expect(table_rows).to eq([
                      [ "Freshman", "3", "1", "27.3%" ],
                      [ "Sophomore", "2", "1", "18.2%" ],
                      [ "Junior", "2", "1", "18.2%" ],
                      [ "Senior", "3", "2", "27.3%" ],
                      [ "Not listed", "1", "1", "9.1%" ]
                    ])
               end

               it "T-US14-9 (sunny): Choosing an earlier school year charts that year's " \
                  "attendance" do
                    summary(year: "2025")

                    expect(bar_counts).to eq("Freshman" => "0", "Sophomore" => "0", "Junior" => "0",
                                             "Senior" => "2")
                    expect(bar_value("Senior")).to eq("2 (100%)")
               end

               it "T-US14-10 (sunny): Each event's drill-down shows that event's attendance by " \
                  "classification" do
                    summary

                    expect(drill_down("Fall General Meeting").at_css("h3").text)
                      .to eq("By classification")
                    expect(drill_down_counts("Fall General Meeting"))
                      .to eq([ "Freshman: 1", "Sophomore: 0", "Junior: 1", "Senior: 2" ])
                    expect(drill_down_counts("October General Meeting"))
                      .to eq([ "Freshman: 1", "Sophomore: 1", "Junior: 1", "Senior: 1",
                               "Not listed: 1" ])
               end

               it "T-US14-11 (sunny): A Graduate bar appears once a graduate student attends" do
                    grad = add_member("Grace", "Hopper", classification: "Graduate")
                    check_in(Event.find_by!(event_name: "Study Night"), grad)
                    summary

                    expect(bar_names)
                      .to eq([ "Freshman", "Sophomore", "Junior", "Senior", "Graduate",
                               "Not listed" ])
                    expect(bar_value("Graduate")).to eq("1 (8.3%)")
               end

               it "T-US14-12 (sunny): The chart sits on the same page as the year's totals and " \
                  "bar chart" do
                    summary

                    sections = html.css("section.card").map { |node| node["id"] }.compact
                    expect(sections)
                      .to include("attendance-chart", "classification-chart", "running-summary")
                    expect(sections.index("classification-chart"))
                      .to be > sections.index("attendance-chart")
               end

               it "T-US14-13 (rainy): Graduate and \"Not listed\" bars are left out when no one " \
                  "in " \
                  "them attended, but Freshman–Senior always show" do
                    summary(year: "2025")

                    expect(bar_names).to eq(%w[Freshman Sophomore Junior Senior])
                    expect(chart.text).not_to include("counts members with no classification")
               end

               it "T-US14-14 (rainy): A member with no classification is counted as \"Not " \
                  "listed\" " \
                  "and the chart explains it" do
                    summary

                    expect(bar_value("Not listed")).to eq("1 (9.1%)")
                    expect(chart.text.squish)
                      .to include('"Not listed" counts members with no classification on file.')
               end

               it "T-US14-15 (rainy): Older records with odd casing or an unknown classification " \
                  "are still grouped correctly" do
                    # update_column skips validation/normalization, like data imported before US-15.
                    zoe.update_column(:classification, "  junior ")
                    liam.update_column(:classification, "Super Senior")
                    summary

                    expect(bar_counts).to eq("Freshman" => "3", "Sophomore" => "2", "Junior" => "3",
                                             "Senior" => "1", "Not listed" => "2")
               end

               it "T-US14-16 (rainy): A member attending several events is counted once per " \
                  "check-in but once in the Members column" do
                    summary

                    freshman = table_rows.find { |cells| cells.first == "Freshman" }
                    expect(freshman).to eq([ "Freshman", "3", "1", "27.3%" ])
               end

               it "T-US14-17 (rainy): Check-ins at upcoming events are not charted" do
                    summary

                    # Sofia also checked in to the upcoming networking night; still 3, not 4.
                    expect(bar_value("Freshman")).to eq("3 (27.3%)")
               end

               it "T-US14-18 (rainy): An event with no check-ins has no classification list in " \
                  "its drill-down" do
                    summary

                    expect(drill_down("Study Night")).to be_nil
               end

               it "T-US14-19 (rainy): When held events have no check-ins, every bar is empty and " \
                  "a message says so" do
                    Attendance.delete_all
                    summary

                    expect(bar_counts).to eq("Freshman" => "0", "Sophomore" => "0", "Junior" => "0",
                                             "Senior" => "0")
                    fractions = bars.map { |node| node.at_css(".class-chart__bar") }
                                    .map { |bar_node| bar_node["data-fraction"] }
                    expect(fractions.uniq).to eq([ "0" ])
                    expect(bar_value("Freshman")).to eq("0 (0%)")
                    expect(chart.at_css("#classification-empty").text)
                      .to include("No one has checked in yet")
               end

               it "T-US14-20 (rainy): The empty-state message is not shown when there are " \
                  "check-ins" do
                    summary

                    expect(chart.at_css("#classification-empty")).to be_nil
               end

               it "T-US14-21 (rainy): The chart is not shown when no events have been held" do
                    Event.delete_all
                    summary

                    expect(response).to have_http_status(:ok)
                    expect(chart).to be_nil
               end

               it "T-US14-22 (rainy): Classification comes from the member's current record, so " \
                  "a member who moves up a year is charted under the new classification" do
                    sofia.update!(classification: "Sophomore")
                    summary

                    expect(bar_counts).to include("Freshman" => "0", "Sophomore" => "5")
               end

               it "T-US14-23 (rainy): A malformed year still shows the current year's chart" do
                    summary(year: "<script>")

                    expect(response).to have_http_status(:ok)
                    expect(bar_value("Freshman")).to eq("3 (27.3%)")
               end
          end
     end

     describe "AC-14.1 [2]: only administrators can see the chart" do
          before { create_school_year_events }

          it "T-US14-24 (rainy): A general member is redirected away and sees no chart" do
               sign_in_as(sofia)
               summary

               expect(response).to redirect_to(dashboard_path)
               expect(response.body).not_to include("Attendance by classification")
          end

          it "T-US14-25 (rainy): A guest is sent to the login page" do
               summary

               expect(response).to redirect_to(login_path)
          end
     end
end
