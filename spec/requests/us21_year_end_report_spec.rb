require "rails_helper"

# US-21: As an Administrator, I want to export a year-end summary report of our attendance,
# so that we can submit it to our national organization.
#
# AC-21.1: Report includes total event count, member attendance, and officer events for the year
# AC-21.2: Report includes attendance per event
# AC-21.3: Report includes graphs of attendance by classification
# AC-21.4: Report can be exported as a CSV
# AC-21.5: Report data matches the totals shown in the Total Event Summary view
#
# Design (work done for US-21):
# - New admin page /admin/year_end_report (linked from the admin dashboard and the Event
#   summary page) with a school-year picker and a "Download CSV" button
#   (/admin/year_end_report.csv?year=2026 -> aiche-attendance-report-2026-27.csv).
# - The report is built from the same EventSummary object as the Total Event Summary (US-15),
#   so its totals always match (AC-21.5).
# - "Officer events" = officer attendance (check-ins by officers), officer-led event counts, and
#   a per-officer table of the events each officer led.
# - The CSV has five sections separated by blank lines: header, Summary, Officer events,
#   Attendance by classification (with a text "graph" column), and Attendance per event
#   (with one column per classification and a totals row).
# - CSV safety: UTF-8 byte-order mark for Excel, RFC 4180 quoting, and text cells that start
#   with = + - @ are prefixed with ' so spreadsheet apps don't run them as formulas.
#
# Time is frozen at Fri Oct 9, 2026 12:00 PM Central, inside the 2026–27 school year.
RSpec.describe "US-21 Year-end summary report", type: :request do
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

     def add_event(name, time, type = "General Meeting", officers: [], location: nil)
          Event.create!(event_name: name, event_time: time, event_type: type, officers:,
                        event_location: location)
     end

     def check_in(event, member, role = "Member")
          Attendance.create!(event:, member:, role_at_time_of_check_in: role,
                             time_of_check_in: event.event_time)
     end

     # Same data as the US-15 spec. 2026–27 so far: 4 events held, 6 member + 5 officer
     # check-ins = 11. Plus one upcoming event and one 2025–26 event.
     def create_school_year_events
          fall_gm = add_event("Fall General Meeting", Time.zone.local(2026, 9, 3, 18),
                              officers: [ admin, maya ], location: "Zachry 102")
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

          add_event("Study Night", Time.zone.local(2026, 10, 5, 19), "Social")

          networking = add_event("Industry Networking Night", Time.zone.local(2026, 10, 20, 18),
                                 "Networking", officers: [ ethan ])
          check_in(networking, sofia) # upcoming, so not counted

          banquet = add_event("Spring Banquet", Time.zone.local(2026, 4, 10, 18), "Social",
                              officers: [ admin ])
          check_in(banquet, liam)
          check_in(banquet, admin, "President")
     end

     def report_page(**query) = get(admin_year_end_report_path, params: query)
     def report_csv(**query) = get(admin_year_end_report_path(format: :csv), params: query)
     def html = Nokogiri::HTML(response.body, nil, "UTF-8")
     def csv_rows = parse_report_csv(response.body.dup.force_encoding("UTF-8"))
     def section(title) = csv_section(csv_rows, title)
     def csv_metrics = section("Summary").drop(1).to_h

     def page_metrics
          html.css("#report-totals [data-metric]").to_h do |node|
               [ node["data-metric"], node.at_css("dd").text.strip ]
          end
     end

     def table(section_id)
          html.css("##{section_id} tbody tr").map do |row|
               row.css("th, td").map { |cell| cell.text.strip }
          end
     end

     # The Total Event Summary (US-15) numbers, read from its page.
     def event_summary_totals(year = nil)
          get admin_event_summary_path, params: { year: }.compact
          page = html
          {
            "Total events held" => page.at_css("#events-held").text.strip,
            "Member attendance" => page.at_css("#member-attendance").text.strip,
            "Officer attendance" => page.at_css("#officer-attendance").text.strip,
            "Total attendance" => page.at_css("#total-attendance").text.strip,
            "Average attendance per event" => page.at_css("#average-attendance").text.strip
          }
     end

     def event_summary_running_rows(year = nil)
          get admin_event_summary_path, params: { year: }.compact
          html.css("#running-summary tbody tr").map do |row|
               cells = row.css("td").map { |td| td.text.strip }
               [ cells[1], cells[3], cells[4], cells[5] ] # event, members, officers, total
          end
     end

     SUMMARY_2026 = {
       "Total events held" => "4", "Member attendance" => "6", "Officer attendance" => "5",
       "Total attendance" => "11", "Average attendance per event" => "2.8",
       "Officer-led events" => "3", "Events with no officer assigned" => "1"
     }.freeze

     context "when signed in as an administrator" do
          before do
               create_school_year_events
               sign_in_as(admin)
          end

          describe "AC-21.1 [1]: total event count, member attendance, and officer events" do
               it "T-US21-1 (sunny): The admin dashboard and the event summary link to the " \
                  "year-end report" do
                    get admin_dashboard_path
                    expect(html.at_css("a[href='#{admin_year_end_report_path}']")&.text&.strip)
                      .to eq("Year-end report")

                    get admin_event_summary_path, params: { year: "2025" }
                    expect(html.at_css("#year-end-report-link")["href"])
                      .to eq(admin_year_end_report_path(year: 2025))
               end

               it "T-US21-2 (sunny): The report page shows the year's event count, member, " \
                  "officer, " \
                  "and total attendance" do
                    report_page

                    expect(response).to have_http_status(:ok)
                    expect(html.at_css("h1").text).to eq("Year-end report 2026–27")
                    expect(page_metrics).to eq(SUMMARY_2026)
               end

               it "T-US21-3 (sunny): The report lists officer events: each officer's events led " \
                  "and their attendance" do
                    report_page

                    expect(table("officer-events")).to eq([
                      [ "Avery Adams", "1", "2", "2", "4", "4" ],
                      [ "Ethan Nguyen", "1", "3", "2", "5", "5" ],
                      [ "Maya Patel", "2", "3", "3", "6", "3" ],
                      [ "No officer assigned", "1", "0", "0", "0", "0" ]
                    ])
               end

               it "T-US21-4 (sunny): The CSV Summary section has the same yearly totals" do
                    report_csv

                    expect(section("Summary").first).to eq(%w[Metric Value])
                    expect(csv_metrics).to eq(SUMMARY_2026)
               end

               it "T-US21-5 (sunny): The CSV Officer events section lists each officer's events " \
                  "and attendance" do
                    report_csv

                    expect(section("Officer events")).to eq([
                      [ "Officer", "Events led", "Member attendance", "Officer attendance",
                        "Total attendance", "Average per event" ],
                      [ "Avery Adams", "1", "2", "2", "4", "4" ],
                      [ "Ethan Nguyen", "1", "3", "2", "5", "5" ],
                      [ "Maya Patel", "2", "3", "3", "6", "3" ],
                      [ "No officer assigned", "1", "0", "0", "0", "0" ]
                    ])
               end

               it "T-US21-6 (rainy): Upcoming events are not counted, even for the officer " \
                  "leading them" do
                    report_csv

                    expect(csv_metrics["Total events held"]).to eq("4")
                    expect(section("Officer events").assoc("Ethan Nguyen")[1]).to eq("1")
                    expect(csv_rows.flatten).not_to include("Industry Networking Night")
               end

               it "T-US21-7 (rainy): A year with no events held reports zeros and says so" do
                    Event.delete_all
                    report_page

                    expect(page_metrics.values).to eq(%w[0 0 0 0 0 0 0])
                    expect(html.at_css("#no-events").text)
                      .to include("No events have been held yet")
                    expect(html.at_css("#officer-events, #classification-chart, #event-attendance"))
                      .to be_nil

                    report_csv
                    expect(csv_metrics.values).to eq(%w[0 0 0 0 0 0 0])
                    expect(section("Officer events").last).to eq([ "No events held" ])
               end

               it "T-US21-8 (rainy): When every event has an officer, no events are counted as " \
                  "unassigned" do
                    Event.find_by!(event_name: "Study Night").update!(officers: [ maya ])
                    report_csv

                    expect(csv_metrics).to include("Officer-led events" => "4",
                                                   "Events with no officer assigned" => "0")
                    expect(section("Officer events").map(&:first))
                      .not_to include("No officer assigned")
               end
          end

          describe "AC-21.2 [1]: attendance per event" do
               it "T-US21-9 (sunny): The report page lists every held event with its attendance " \
                  "and classification breakdown" do
                    report_page

                    expect(table("event-attendance")).to eq([
                      [ "Sep 3, 2026", "Fall General Meeting", "General Meeting",
                        "Avery Adams; Maya Patel",
                        "2", "2", "4", "1", "0", "1", "2", "0", "0" ],
                      [ "Sep 17, 2026", "Resume Workshop", "Professional Development", "Maya Patel",
                        "1", "1", "2", "1", "1", "0", "0", "0", "0" ],
                      [ "Oct 1, 2026", "October General Meeting", "General Meeting", "Ethan Nguyen",
                        "3", "2", "5", "1", "1", "1", "1", "0", "1" ],
                      [ "Oct 5, 2026", "Study Night", "Social", "None",
                        "0", "0", "0", "0", "0", "0", "0", "0", "0" ]
                    ])
                    headers = html.css("#event-attendance thead th").map { |th| th.text.strip }
                    expect(headers.last(6))
                      .to eq(%w[Freshman Sophomore Junior Senior Graduate] + [ "Not listed" ])
               end

               it "T-US21-10 (sunny): The CSV lists each held event in date order with a totals " \
                  "row" do
                    report_csv

                    expect(section("Attendance per event")).to eq([
                      [ "Date", "Event", "Series", "Location", "Officers in charge",
                        "Member attendance",
                        "Officer attendance", "Total attendance", "Freshman", "Sophomore", "Junior",
                        "Senior", "Graduate", "Not listed" ],
                      [ "2026-09-03", "Fall General Meeting", "General Meeting", "Zachry 102",
                        "Avery Adams; Maya Patel", "2", "2", "4", "1", "0", "1", "2", "0", "0" ],
                      [ "2026-09-17", "Resume Workshop", "Professional Development", "",
                        "Maya Patel", "1", "1", "2", "1", "1", "0", "0", "0", "0" ],
                      [ "2026-10-01", "October General Meeting", "General Meeting", "",
                        "Ethan Nguyen", "3", "2", "5", "1", "1", "1", "1", "0", "1" ],
                      [ "2026-10-05", "Study Night", "Social", "", "None",
                        "0", "0", "0", "0", "0", "0", "0", "0", "0" ],
                      [ "Total", "", "", "", "", "6", "5", "11", "3", "2", "2", "3", "0", "1" ]
                    ])
               end

               it "T-US21-11 (sunny): Each event name on the report page links to the event" do
                    report_page

                    workshop = Event.find_by!(event_name: "Resume Workshop")
                    expect(html.at_css("#event-attendance a[href='#{event_path(workshop)}']")&.text)
                      .to eq("Resume Workshop")
               end

               it "T-US21-12 (rainy): A held event with no check-ins or officer is listed with " \
                  "zeros and \"None\"" do
                    report_csv

                    study = section("Attendance per event").assoc("2026-10-05")
                    expect(study[1]).to eq("Study Night")
                    expect(study[4]).to eq("None")
                    expect(study.drop(5).uniq).to eq([ "0" ])
               end

               it "T-US21-13 (rainy): Commas, quotes, and line breaks in event data are quoted " \
                  "correctly in the CSV" do
                    add_event(%(Coffee, "Chai" & Chat), Time.zone.local(2026, 10, 6, 9), "Social",
                              location: "MSC 2400,\nRoom B")
                    report_csv

                    expect(response.body).to include(%("Coffee, ""Chai"" & Chat"))
                    row = section("Attendance per event").assoc("2026-10-06")
                    expect(row[1]).to eq(%(Coffee, "Chai" & Chat))
                    expect(row[3]).to eq("MSC 2400,\nRoom B")
                    expect(row.size).to eq(14)
               end

               it "T-US21-14 (rainy): Text that looks like a spreadsheet formula is neutralized" do
                    add_event("=HYPERLINK(\"http://evil.test\",\"Click\")",
                              Time.zone.local(2026, 10, 6, 9),
                              "Social")
                    add_event("+1 Social", Time.zone.local(2026, 10, 7, 9), "Social")
                    report_csv

                    names = section("Attendance per event").map { |row| row[1] }
                    expect(names)
                      .to include("'=HYPERLINK(\"http://evil.test\",\"Click\")", "'+1 Social")
                    expect(names.grep(/\A[=+]/)).to be_empty
               end

               it "T-US21-15 (rainy): HTML in an event name is escaped on the report page" do
                    add_event("<b>Bold</b> Night", Time.zone.local(2026, 10, 8, 18), "Social")
                    report_page

                    expect(response.body).not_to include("<b>Bold</b>")
                    expect(response.body).to include("&lt;b&gt;Bold&lt;/b&gt; Night")
               end

               it "T-US21-16 (rainy): Accented names come through intact in the UTF-8 CSV" do
                    officer = add_member("José", "Núñez", role: "Officer",
                                         classification: "Senior")
                    Event.find_by!(event_name: "Study Night").update!(officers: [ officer ])
                    report_csv

                    expect(section("Officer events").map(&:first)).to include("José Núñez")
               end
          end

          describe "AC-21.3 [1]: graphs of attendance by classification" do
               it "T-US21-17 (sunny): The report page shows the classification bar chart" do
                    report_page

                    chart = html.at_css("#classification-chart")
                    expect(chart.at_css("h2").text.strip).to eq("Attendance by classification")
                    bars = chart.css(".class-chart__row").to_h do |node|
                         value = node.at_css(".class-chart__value").text.squish
                         [ node["data-classification"], value ]
                    end
                    expect(bars).to eq("Freshman" => "3 (27.3%)", "Sophomore" => "2 (18.2%)",
                                       "Junior" => "2 (18.2%)", "Senior" => "3 (27.3%)",
                                       "Not listed" => "1 (9.1%)")
               end

               it "T-US21-18 (sunny): The CSV includes the classification graph as a table with " \
                  "text bars scaled to the largest group" do
                    report_csv

                    expect(section("Attendance by classification")).to eq([
                      [ "Classification", "Check-ins", "Members", "Share of check-ins", "Graph" ],
                      [ "Freshman", "3", "1", "27.3%", "#" * 20 ],
                      [ "Sophomore", "2", "1", "18.2%", "#" * 13 ],
                      [ "Junior", "2", "1", "18.2%", "#" * 13 ],
                      [ "Senior", "3", "2", "27.3%", "#" * 20 ],
                      [ "Not listed", "1", "1", "9.1%", "#" * 7 ],
                      [ "Total", "11", "6", "100.0%", "" ]
                    ])
               end

               it "T-US21-19 (sunny): An earlier year's graph shows that year's classifications" do
                    report_csv(year: "2025")

                    expect(section("Attendance by classification").drop(1)).to eq([
                      [ "Freshman", "0", "0", "0.0%", "" ],
                      [ "Sophomore", "0", "0", "0.0%", "" ],
                      [ "Junior", "0", "0", "0.0%", "" ],
                      [ "Senior", "2", "2", "100.0%", "#" * 20 ],
                      [ "Total", "2", "2", "100.0%", "" ]
                    ])
               end

               it "T-US21-20 (rainy): With events held but no check-ins, the graph is empty and " \
                  "shares are 0%" do
                    Attendance.delete_all
                    report_csv

                    rows = section("Attendance by classification").drop(1)
                    expect(rows.map { |row| row[4] }.uniq).to eq([ "" ])
                    expect(rows.last).to eq([ "Total", "0", "0", "0.0%", "" ])

                    report_page
                    expect(html.at_css("#classification-empty")).not_to be_nil
               end
          end

          describe "AC-21.4 [1]: export as CSV" do
               it "T-US21-21 (sunny): The CSV downloads as an attachment named for the school " \
                  "year" do
                    report_csv

                    expect(response).to have_http_status(:ok)
                    expect(response.media_type).to eq("text/csv")
                    expect(response.headers["Content-Type"]).to include("charset=utf-8")
                    expect(response.headers["Content-Disposition"]).to include("attachment")
                    expect(response.headers["Content-Disposition"])
                      .to include('filename="aiche-attendance-report-2026-27.csv"')
               end

               it "T-US21-22 (sunny): The CSV starts with a byte-order mark and a report header" do
                    report_csv

                    body = response.body.dup.force_encoding("UTF-8")
                    expect(body).to start_with("﻿AIChE Year-End Attendance Report\r\n")
                    expect(csv_rows.take(5)).to eq([
                      [ "AIChE Year-End Attendance Report" ],
                      [ "School year", "2026–27" ],
                      [ "Period", "Aug 1, 2026 – Oct 9, 2026" ],
                      [ "Status", "Year to date" ],
                      [ "Generated", "2026-10-09 12:00 CDT" ]
                    ])
               end

               it "T-US21-23 (sunny): The CSV has its five sections in order, separated by blank " \
                  "lines" do
                    report_csv

                    titles = csv_rows.each_cons(2).filter_map do |before, row|
                         row.first if before.empty?
                    end
                    expect(titles)
                      .to eq([ "Summary", "Officer events", "Attendance by classification",
                                           "Attendance per event" ])
                    expect(response.body).to end_with("\r\n")
                    expect(response.body.scan("\r\n\r\n").size).to eq(4)
               end

               it "T-US21-24 (sunny): The report page has a Download CSV button for the chosen " \
                  "year" do
                    report_page(year: "2025")

                    link = html.at_css("#download-csv")
                    expect(link.text.strip).to eq("Download CSV")
                    expect(link["href"]).to eq(admin_year_end_report_path(year: 2025, format: :csv))
                    expect(link["download"]).to eq("aiche-attendance-report-2025-26.csv")
               end

               it "T-US21-25 (sunny): A past year's CSV is marked final and covers the whole " \
                  "year" do
                    report_csv(year: "2025")

                    expect(response.headers["Content-Disposition"])
                      .to include("aiche-attendance-report-2025-26.csv")
                    expect(csv_rows.take(4).drop(1)).to eq([
                      [ "School year", "2025–26" ],
                      [ "Period", "Aug 1, 2025 – Jul 31, 2026" ],
                      [ "Status", "Final (school year complete)" ]
                    ])
                    expect(csv_metrics["Total events held"]).to eq("1")
               end

               it "T-US21-26 (sunny): The report page says whether the year is final or year to " \
                  "date" do
                    report_page
                    expect(html.at_css("#report-status").text).to start_with("Year to date")
                    expect(html.at_css("#report-period").text)
                      .to include("Aug 1, 2026 – Oct 9, 2026")

                    report_page(year: "2025")
                    expect(html.at_css("#report-status").text).to start_with("Final")
               end

               it "T-US21-27 (sunny): The year dropdown lists every school year, newest first" do
                    report_page

                    options = html.css("select[name='year'] option").map do |option|
                         option.text.strip
                    end
                    expect(options).to eq([ "2026–27", "2025–26" ])
                    expect(html.at_css("select[name='year'] option[selected]").text)
                      .to eq("2026–27")
               end

               it "T-US21-28 (rainy): An unknown, future, or malformed year falls back to the " \
                  "current school year" do
                    [ "1999", "2030", "abc", "2026; DROP TABLE events" ].each do |year|
                         report_csv(year:)

                         expect(response).to have_http_status(:ok)
                         expect(response.headers["Content-Disposition"]).to include("2026-27.csv")
                         expect(csv_metrics["Total events held"]).to eq("4")
                    end

                    get admin_year_end_report_path(format: :csv), params: { year: [ "2025" ] }
                    expect(response.headers["Content-Disposition"]).to include("2026-27.csv")
                    expect(Event.count).to eq(6)
               end

               it "T-US21-29 (rainy): Formats other than HTML and CSV are refused" do
                    %i[json xml].each do |format|
                         get admin_year_end_report_path(format:)

                         expect(response).to have_http_status(:not_acceptable)
                    end
               end

               it "T-US21-30 (rainy): Every CSV row has the same number of columns as its " \
                  "section header" do
                    report_csv

                    titles = [ "Officer events", "Attendance by classification",
                               "Attendance per event" ]
                    titles.each do |title|
                         header, *rows = section(title)
                         expect(rows.map(&:size).uniq).to eq([ header.size ]), title
                    end
               end
          end

          describe "AC-21.5 [1]: report data matches the Total Event Summary" do
               it "T-US21-31 (sunny): The report page totals match the event summary" do
                    expected = event_summary_totals
                    report_page

                    expect(page_metrics.slice(*expected.keys)).to eq(expected)
               end

               it "T-US21-32 (sunny): The CSV totals match the event summary for every school " \
                  "year" do
                    [ nil, "2026", "2025" ].each do |year|
                         expected = event_summary_totals(year)
                         report_csv(year:)

                         expect(csv_metrics.slice(*expected.keys)).to eq(expected)
                    end
               end

               it "T-US21-33 (sunny): The CSV's per-event attendance matches the event summary's " \
                  "running summary" do
                    expected = event_summary_running_rows
                    report_csv

                    event_rows = section("Attendance per event")[1..-2]
                    actual = event_rows.map { |row| [ row[1], row[5], row[6], row[7] ] }
                    expect(actual).to eq(expected)
               end

               it "T-US21-34 (sunny): The CSV classification totals match the event summary's " \
                  "chart" do
                    get admin_event_summary_path
                    chart_counts = html.css("#classification-table tbody tr").map do |row|
                         row.css("th, td").first(2).map { |cell| cell.text.strip }
                    end
                    report_csv

                    class_rows = section("Attendance by classification")[1..-2]
                    expect(class_rows.map { |row| row.first(2) }).to eq(chart_counts)
               end

               it "T-US21-35 (rainy): A new check-in changes the event summary and the report " \
                  "the same way" do
                    check_in(Event.find_by!(event_name: "Study Night"), zoe)
                    expected = event_summary_totals
                    report_csv

                    expect(expected["Total attendance"]).to eq("12")
                    expect(csv_metrics.slice(*expected.keys)).to eq(expected)
               end

               it "T-US21-36 (rainy): An event earlier today counts in both, one later today in " \
                  "neither" do
                    morning = add_event("Morning Coffee Chat", Time.zone.local(2026, 10, 9, 9),
                                        "Social")
                    check_in(morning, liam)
                    add_event("Evening Info Session", Time.zone.local(2026, 10, 9, 19), "Social")
                    expected = event_summary_totals
                    report_csv

                    expect(expected["Total events held"]).to eq("5")
                    expect(csv_metrics.slice(*expected.keys)).to eq(expected)
                    expect(csv_rows.flatten).not_to include("Evening Info Session")
               end
          end
     end

     describe "AC-21.4 [2]: only administrators can see or export the report" do
          before { create_school_year_events }

          it "T-US21-37 (rainy): A general member is redirected and gets no CSV" do
               sign_in_as(sofia)
               report_csv

               expect(response).to redirect_to(dashboard_path)
               expect(response.headers["Content-Disposition"]).to be_nil
               expect(response.body).not_to include("Attendance per event")
          end

          it "T-US21-38 (sunny): An Officer can open the year-end report, since officers are " \
             "administrators" do
               sign_in_as(maya)
               report_page

               expect(response).to have_http_status(:ok)
          end

          it "T-US21-39 (rainy): A guest is sent to the login page for the page and the CSV" do
               report_page
               expect(response).to redirect_to(login_path)

               report_csv
               expect(response).to redirect_to(login_path)
          end
     end
end
