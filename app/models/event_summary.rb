# US-15: year-to-date event and attendance summary for the admin "Event summary" page.
#
# - A school year runs Aug 1 – Jul 31 and is named by the year it starts in (2026 = 2026–27).
# - Only events that have already happened count ("events held so far").
# - A check-in counts as officer attendance when the member's role at check-in was anything
#   other than "Member" (Officer, President, Treasurer, ...). Otherwise it is member attendance.
class EventSummary
     SCHOOL_YEAR_START_MONTH = 8
     MEMBER_ROLE = "Member".freeze
     NO_OFFICER  = "No officer assigned".freeze

     # One held event plus the running totals up to and including it (AC-15.1).
     # The check-in lists (sorted by last name) power the "who attended" drill-down.
     Row = Struct.new(:event, :member_check_ins, :officer_check_ins, :events_so_far,
                      :running_members, :running_officers, keyword_init: true) do
          def member_count = member_check_ins.size
          def officer_count = officer_check_ins.size
          def total = member_count + officer_count
          def running_total = running_members + running_officers
     end

     # A bin of held events with combined totals (AC-15.2, AC-15.3).
     # A group always has at least one row.
     Group = Struct.new(:name, :rows, keyword_init: true) do
          def event_count = rows.size
          def member_count = rows.sum(&:member_count)
          def officer_count = rows.sum(&:officer_count)
          def total = member_count + officer_count
          def average = (total.to_f / event_count).round(1)
     end

     attr_reader :school_year, :rows

     def self.school_year_for(time)
          time.month >= SCHOOL_YEAR_START_MONTH ? time.year : time.year - 1
     end

     # 2026 => "2026–27"
     def self.label(year)
          format("%d–%02d", year, (year + 1) % 100)
     end

     # School years an admin can pick, newest first: from the earliest event's year to this year.
     def self.available_years(now = Time.current)
          current = school_year_for(now)
          first_event_time = Event.minimum(:event_time)
          return [ current ] if first_event_time.nil?

          first = school_year_for(first_event_time.in_time_zone)
          ([ first, current ].min..current).to_a.reverse
     end

     def initialize(school_year:, now: Time.current)
          @school_year = school_year
          @now = now
          @rows = build_rows
     end

     def label = self.class.label(school_year)
     def events_held = rows.size
     def member_attendance = rows.sum(&:member_count)
     def officer_attendance = rows.sum(&:officer_count)
     def total_attendance = member_attendance + officer_attendance
     def average_attendance
          events_held.zero? ? 0 : (total_attendance.to_f / events_held).round(1)
     end

     # Bar length in the attendance chart: the event's total as a share of the busiest
     # event (0 to 1).
     # An event with no check-ins gets an empty bar (this also avoids dividing by zero).
     def bar_fraction(row)
          return 0 if row.total.zero?

          (row.total.to_f / rows.map(&:total).max).round(4)
     end

     # AC-15.2: events binned by the officer leading them, sorted by officer name.
     # An event led by several officers is listed under each of them.
     # Events with no officer come last.
     def by_officer
          bins = Hash.new { |hash, officer| hash[officer] = [] }
          unassigned = []

          rows.each do |row|
               if row.event.officers.empty?
                    unassigned << row
               else
                    row.event.officers.each { |officer| bins[officer] << row }
               end
          end

          sorted = bins.sort_by { |officer, _| [ officer.full_name.downcase, officer.id ] }
          groups = sorted.map { |officer, led_rows|
 Group.new(name: officer.full_name, rows: led_rows) }
          groups << Group.new(name: NO_OFFICER, rows: unassigned) if unassigned.any?
          groups
     end

     # AC-15.3: events binned by repeating series (their event type), sorted by series name.
     def by_series
          rows.group_by { |row| row.event.event_type.event_type }
              .sort_by { |name, _| name.downcase }
              .map { |name, series_rows| Group.new(name: name, rows: series_rows) }
     end

  private

       def build_rows
            running_members = 0
            running_officers = 0

            held_events.each_with_index.map do |event, index|
                 check_ins = event.attendances.sort_by { |check_in| name_sort_key(check_in.member) }
                 members, officers = check_ins.partition { |check_in| member_check_in?(check_in) }
                 running_members += members.size
                 running_officers += officers.size

                 Row.new(event: event, member_check_ins: members, officer_check_ins: officers,
                         events_so_far: index + 1, running_members: running_members,
                         running_officers: running_officers)
            end
       end

       def name_sort_key(member)
            [ member.last_name.downcase, member.first_name.downcase, member.id ]
       end

       def member_check_in?(check_in)
            check_in.role_at_check_in.role_name.casecmp?(MEMBER_ROLE)
       end

       def held_events
            Event.includes(:event_type, :officers, attendances: [ :role_at_check_in, :member ])
                 .where(event_time: year_range)
                 .where(event_time: ..@now)
                 .order(:event_time, :id)
       end

       def year_range
            start = Time.zone.local(school_year, SCHOOL_YEAR_START_MONTH, 1)
            start...start.next_year
       end
end
