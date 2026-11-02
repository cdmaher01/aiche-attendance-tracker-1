# US-21: year-end attendance report for the national organization, viewable on the admin
# "Year-end report" page and downloadable as a CSV file.
#
# Every number comes from the same EventSummary that powers the Total Event Summary page
# (US-15), so the report always matches it (AC-21.5): same school year (Aug 1 – Jul 31),
# same "events held so far" rule, same member/officer split.
class YearEndReport
     # Longest text bar in the CSV classification "graph" (AC-21.3).
     CSV_BAR_WIDTH = 20
     CSV_BAR_CHAR = "#".freeze
     # Spreadsheet apps run cells that start with these as formulas, so text cells that do are
     # prefixed with an apostrophe (CSV injection guard).
     FORMULA_START = /\A[=+\-@\t\r]/
     # Byte-order mark so Excel opens the file as UTF-8 (keeps "2026–27" and accented names
     # intact).
     BOM = "﻿".freeze

     attr_reader :summary

     delegate :school_year, :label, :rows, :events_held, :member_attendance, :officer_attendance,
              :total_attendance, :average_attendance, :by_officer, to: :summary

     def initialize(school_year:, now: Time.current)
          @now = now
          @summary = EventSummary.new(school_year:, now:)
     end

     # --- AC-21.1: yearly totals ---

     # Held events with at least one officer assigned to lead them.
     def officer_led_events = rows.count { |row| row.event.officers.any? }
     def events_without_officer = events_held - officer_led_events

     # Metric name and value, in report order. The page and the CSV both use this list.
     def summary_metrics
          [
            [ "Total events held", events_held ],
            [ "Member attendance", member_attendance ],
            [ "Officer attendance", officer_attendance ],
            [ "Total attendance", total_attendance ],
            [ "Average attendance per event", average_attendance ],
            [ "Officer-led events", officer_led_events ],
            [ "Events with no officer assigned", events_without_officer ]
          ]
     end

     # --- AC-21.3: attendance by classification ---

     # Groups shown in the report's graph (Graduate / Not listed only when they attended).
     def classification_totals = summary.by_classification
     # Every group, for fixed per-event CSV columns.
     def classification_columns = EventSummary::CLASSIFICATION_GROUPS

     # --- Report period ---

     def year_start = Time.zone.local(school_year, EventSummary::SCHOOL_YEAR_START_MONTH, 1)
     def year_end = year_start.next_year - 1.day

     # True once the whole school year is over, so the report is final rather than "so far".
     def complete? = @now.to_date > year_end.to_date

     # "Aug 1, 2026 – Oct 9, 2026": the dates the report covers.
     def period
          last_day = complete? ? year_end : @now
          "#{year_start.strftime('%b %-d, %Y')} – #{last_day.strftime('%b %-d, %Y')}"
     end

     # aiche-attendance-report-2026-27.csv
     def filename
          format("aiche-attendance-report-%d-%02d.csv", school_year, (school_year + 1) % 100)
     end

     # --- AC-21.4: CSV export ---

     def to_csv
          BOM + csv_sections.map { |section| section.map { |values| csv_line(values) }.join }
                            .join("\r\n")
     end

     # "Maya Patel; Avery Adams", or "None" when no officer is assigned.
     def self.officer_names(event)
          names = event.officers.map(&:full_name).sort_by(&:downcase)
          names.empty? ? "None" : names.join("; ")
     end

     # Numbers as the summary page shows them: 2.8, 3 (not 3.0), 0.
     def self.number(value)
          value.is_a?(Float) ? value.round(1).to_s.delete_suffix(".0") : value.to_s
     end

     # "#####" scaled to the largest group; any non-zero group gets at least one mark.
     def self.text_bar(fraction)
          return "" if fraction.zero?

          CSV_BAR_CHAR * [ (fraction * CSV_BAR_WIDTH).round, 1 ].max
     end

  private

       def csv_sections
            [ header_section, summary_section, officer_section, classification_section,
              event_section ]
       end

       def header_section
            [
              [ "AIChE Year-End Attendance Report" ],
              [ "School year", label ],
              [ "Period", period ],
              [ "Status", complete? ? "Final (school year complete)" : "Year to date" ],
              [ "Generated", @now.strftime("%Y-%m-%d %H:%M %Z") ]
            ]
       end

       # AC-21.1
       def summary_section
            [ [ "Summary" ], %w[Metric Value] ] + summary_metrics
       end

       # AC-21.1: officer events, one row per officer (plus "No officer assigned").
       def officer_section
            rows = by_officer.map do |group|
                 [ group.name, group.event_count, group.member_count, group.officer_count,
                   group.total, group.average ]
            end
            rows = [ [ "No events held" ] ] if rows.empty?
            [ [ "Officer events" ],
              [ "Officer", "Events led", "Member attendance", "Officer attendance",
                "Total attendance", "Average per event" ] ] + rows
       end

       # AC-21.3: the classification graph as a table with a text bar column.
       def classification_section
            rows = classification_totals.map do |group|
                 [ group.name, group.check_ins, group.members, format("%.1f%%", group.share),
                   self.class.text_bar(group.fraction) ]
            end
            share = total_attendance.zero? ? "0.0%" : "100.0%"
            [ [ "Attendance by classification" ],
              [ "Classification", "Check-ins", "Members", "Share of check-ins", "Graph" ] ] +
              rows + [ [ "Total", total_attendance, distinct_attendees, share, "" ] ]
       end

       # AC-21.2: attendance per event, with its classification breakdown.
       def event_section
            header = [ "Date", "Event", "Series", "Location", "Officers in charge",
                       "Member attendance", "Officer attendance", "Total attendance" ] +
                     classification_columns
            event_rows = rows.map do |row|
                 counts = row.by_classification(all: true).map(&:check_ins)
                 [ row.event.event_time.strftime("%Y-%m-%d"), row.event.event_name,
                   row.event.event_type.event_type, row.event.event_location.to_s,
                   self.class.officer_names(row.event), row.member_count, row.officer_count,
                   row.total ] + counts
            end
            column_totals = summary.by_classification(all: true).map(&:check_ins)
            totals = [ "Total", "", "", "", "", member_attendance, officer_attendance,
                       total_attendance ] + column_totals
            [ [ "Attendance per event" ], header ] + event_rows + [ totals ]
       end

       def distinct_attendees = rows.flat_map(&:check_ins).map(&:member_id).uniq.size

       # One RFC 4180 line. Numbers are written as-is; text is guarded against formulas and
       # quoted when it contains a comma, quote, line break, or edge spaces.
       def csv_line(values)
            values.map { |value| csv_cell(value) }.join(",") + "\r\n"
       end

       def csv_cell(value)
            return self.class.number(value) if value.is_a?(Numeric)

            text = value.to_s
            text = "'#{text}" if text.match?(FORMULA_START)
            return text unless text.match?(/[",\r\n]|\A\s|\s\z/)

            %("#{text.gsub('"', '""')}")
       end
end
