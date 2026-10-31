require "rails_helper"

# Unit tests for the model code added by US-14 (attendance by classification) and US-21
# (year-end report + CSV). The request specs cover the pages; these cover edge cases directly.
RSpec.describe "US-14 / US-21 report models" do
     include ActiveSupport::Testing::TimeHelpers

     def add_member(first, classification: nil, role: "Member")
          Member.create!(first_name: first, last_name: "Test", email: "#{first.downcase}@tamu.edu",
                         role:, classification:)
     end

     def add_event(name, time, officers: [])
          Event.create!(event_name: name, event_time: time, event_type: "General Meeting",
                        officers:)
     end

     def check_in(event, member, role = "Member")
          Attendance.create!(event:, member:, role_at_time_of_check_in: role,
                             time_of_check_in: event.event_time)
     end

     def report(year = 2026, now: Time.zone.local(2026, 10, 9, 12))
          YearEndReport.new(school_year: year, now:)
     end

     describe "US-14 EventSummary.classification_of" do
          it "T-US14-26 (sunny): Returns the standard classification name" do
               expect(EventSummary.classification_of(Member.new(classification: "Junior")))
                 .to eq("Junior")
          end

          it "T-US14-27 (rainy): Ignores case and surrounding spaces on older records" do
               member = Member.new.tap { |record| record[:classification] = " sOPHOMORE " }
               expect(EventSummary.classification_of(member))
                 .to eq("Sophomore")
          end

          it "T-US14-28 (rainy): Blank, missing, and unknown classifications are \"Not listed\"" do
               [ nil, "", "   ", "Super Senior", "5th year" ].each do |value|
                    member = Member.new.tap { |record| record[:classification] = value }
                    expect(EventSummary.classification_of(member))
                      .to eq("Not listed"), value.inspect
               end
          end
     end

     describe "US-14 EventSummary.classification_breakdown" do
          it "T-US14-29 (sunny): Counts check-ins and distinct members per classification" do
               junior = add_member("Jay", classification: "Junior")
               senior = add_member("Sam", classification: "Senior")
               first = add_event("One", 2.days.ago)
               second = add_event("Two", 1.day.ago)
               check_in(first, junior)
               check_in(second, junior)
               check_in(first, senior, "Officer")

               counts = EventSummary.classification_breakdown(Attendance.includes(:member).to_a)

               summary = counts.map do |cc|
                    [ cc.name, cc.check_ins, cc.members, cc.share, cc.fraction ]
               end
               expect(summary).to eq([
                 [ "Freshman", 0, 0, 0.0, 0 ],
                 [ "Sophomore", 0, 0, 0.0, 0 ],
                 [ "Junior", 2, 1, 66.7, 1.0 ],
                 [ "Senior", 1, 1, 33.3, 0.5 ]
               ])
          end

          it "T-US14-30 (sunny): all: true keeps every group, including Graduate and Not listed" do
               expect(EventSummary.classification_breakdown([], all: true).map(&:name))
                 .to eq(%w[Freshman Sophomore Junior Senior Graduate] + [ "Not listed" ])
          end

          it "T-US14-31 (rainy): With no check-ins, the four core groups are all zero" do
               counts = EventSummary.classification_breakdown([])

               expect(counts.map(&:name)).to eq(%w[Freshman Sophomore Junior Senior])
               expect(counts.map { |cc| [ cc.check_ins, cc.members, cc.share, cc.fraction ] }.uniq)
                 .to eq([ [ 0, 0, 0.0, 0 ] ])
          end

          it "T-US14-32 (sunny): EventSummary#by_classification covers only held events of the " \
             "year" do
               travel_to(Time.zone.local(2026, 10, 9, 12)) do
                    grad = add_member("Gia", classification: "Graduate")
                    check_in(add_event("Held", Time.zone.local(2026, 9, 1, 18)), grad)
                    check_in(add_event("Upcoming", Time.zone.local(2026, 11, 1, 18)), grad)
                    check_in(add_event("Last year", Time.zone.local(2026, 7, 1, 18)), grad)

                    counts = EventSummary.new(school_year: 2026).by_classification
                    graduate = counts.find { |count| count.name == "Graduate" }
                    expect(graduate.check_ins).to eq(1)
               end
          end

          it "T-US14-33 (sunny): A Row's breakdown covers just that event" do
               travel_to(Time.zone.local(2026, 10, 9, 12)) do
                    fresh = add_member("Fay", classification: "Freshman")
                    check_in(add_event("Only", Time.zone.local(2026, 9, 1, 18)), fresh)

                    row = EventSummary.new(school_year: 2026).rows.first
                    expect(row.check_ins.size).to eq(1)
                    expect(row.by_classification(all: true).map(&:check_ins))
                      .to eq([ 1, 0, 0, 0, 0, 0 ])
               end
          end
     end

     describe "US-14 / US-21 EventSummary.choose_year" do
          it "T-US21-40 (sunny): Picks the requested year when it is offered" do
               expect(EventSummary.choose_year("2025", [ 2026, 2025 ])).to eq(2025)
               expect(EventSummary.choose_year(2025, [ 2026, 2025 ])).to eq(2025)
          end

          it "T-US21-41 (rainy): Falls back to the newest year for anything else" do
               [ nil, "", "2024", "abc", [ "2025" ] ].each do |requested|
                    expect(EventSummary.choose_year(requested, [ 2026, 2025 ])).to eq(2026)
               end
          end
     end

     describe "US-21 YearEndReport" do
          it "T-US21-42 (sunny): Names the CSV file after the school year" do
               expect(report(2026).filename).to eq("aiche-attendance-report-2026-27.csv")
               expect(report(2099).filename).to eq("aiche-attendance-report-2099-00.csv")
               expect(report(2009).filename).to eq("aiche-attendance-report-2009-10.csv")
          end

          it "T-US21-43 (sunny): Lists the summary metrics in report order" do
               expect(report.summary_metrics.map(&:first)).to eq([
                 "Total events held", "Member attendance", "Officer attendance", "Total attendance",
                 "Average attendance per event", "Officer-led events",
                 "Events with no officer assigned"
               ])
          end

          it "T-US21-44 (sunny): Counts officer-led events and events with no officer" do
               officer = add_member("Ola", role: "Officer")
               add_event("Led", Time.zone.local(2026, 9, 1, 18), officers: [ officer ])
               co_lead = add_member("Pat", role: "Officer")
               add_event("Co-led", Time.zone.local(2026, 9, 2, 18), officers: [ officer, co_lead ])
               add_event("Alone", Time.zone.local(2026, 9, 3, 18))

               expect([ report.officer_led_events, report.events_without_officer ]).to eq([ 2, 1 ])
          end

          it "T-US21-45 (rainy): The report is year to date until Jul 31 ends, then final" do
               expect(report(2025, now: Time.zone.local(2026, 7, 31, 23, 59)).complete?)
                 .to be(false)
               expect(report(2025, now: Time.zone.local(2026, 7, 31, 23, 59)).period)
                 .to eq("Aug 1, 2025 – Jul 31, 2026")
               expect(report(2025, now: Time.zone.local(2026, 8, 1, 0, 0)).complete?).to be(true)
               expect(report(2026, now: Time.zone.local(2026, 8, 1, 0, 0)).period)
                 .to eq("Aug 1, 2026 – Aug 1, 2026")
          end

          it "T-US21-46 (sunny): YearEndReport.number shows numbers like the summary page" do
               expect([ 2.75, 2.0, 0, 11, 3.33 ].map { |value| YearEndReport.number(value) })
                 .to eq(%w[2.8 2 0 11 3.3])
          end

          it "T-US21-47 (sunny): YearEndReport.text_bar scales to 20 marks with at least one for " \
             "any attendance" do
               expect(YearEndReport.text_bar(1.0)).to eq("#" * 20)
               expect(YearEndReport.text_bar(0.5)).to eq("#" * 10)
               expect(YearEndReport.text_bar(0.01)).to eq("#")
               expect(YearEndReport.text_bar(0)).to eq("")
          end

          it "T-US21-48 (sunny): YearEndReport.officer_names sorts names and says None when " \
             "empty" do
               event = add_event("Pair", 1.day.ago,
                                 officers: [ add_member("Zed", role: "Officer"),
                                             add_member("amy", role: "Officer") ])

               expect(YearEndReport.officer_names(event)).to eq("amy Test; Zed Test")
               expect(YearEndReport.officer_names(add_event("Solo", 1.day.ago))).to eq("None")
          end

          it "T-US21-49 (rainy): CSV text cells are guarded against formulas and quoted when " \
             "needed" do
               travel_to(Time.zone.local(2026, 10, 9, 12)) do
                    names = [ "-Minus", "@At", "\tTab", " Padded ", "Plain" ]
                    names.each_with_index do |name, index|
                         add_event(name, Time.zone.local(2026, 9, index + 1, 18))
                    end
                    csv = report.to_csv

                    # The tab-led name is guarded with ' and, no longer starting with a space,
                    # needs no quotes.
                    expect(csv)
                      .to include(",'-Minus,", ",'@At,", ",'\tTab,", %(," Padded ",), ",Plain,")
               end
          end

          it "T-US21-50 (rainy): An empty year still produces a complete CSV" do
               csv = report(2026).to_csv

               expect(csv).to start_with(YearEndReport::BOM)
               expect(csv)
                 .to include("Total events held,0\r\n", "No events held\r\n", "Total,0,0,0.0%,\r\n")
               expect(csv).to include("Total,,,,,0,0,0,0,0,0,0,0,0\r\n")
          end
     end
end
