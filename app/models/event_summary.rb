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

     # --- US-14: attendance grouped by classification ---
     # Freshman–Senior are always charted (AC-14.1). Graduate students and members with no
     # (or an unrecognized) classification on file get their own bars only when they attended,
     # so every check-in is counted somewhere and the bars always add up to the total.
     CORE_CLASSIFICATIONS = %w[Freshman Sophomore Junior Senior].freeze
     UNCLASSIFIED = "Not listed".freeze
     CLASSIFICATION_GROUPS = (Member::CLASSIFICATIONS + [ UNCLASSIFIED ]).freeze

     # One bar of the classification chart: check-ins, distinct members, % of all check-ins, and
     # bar length relative to the largest group (0 to 1).
     ClassificationCount = Struct.new(:name, :check_ins, :members, :share, :fraction,
                                      keyword_init: true)

     # One held event plus the running totals up to and including it (AC-15.1).
     # The check-in lists (sorted by last name) power the "who attended" drill-down.
     Row = Struct.new(:event, :member_check_ins, :officer_check_ins, :events_so_far,
                      :running_members, :running_officers, keyword_init: true) do
          def member_count = member_check_ins.size
          def officer_count = officer_check_ins.size
          def total = member_count + officer_count
          def running_total = running_members + running_officers
          def check_ins = member_check_ins + officer_check_ins

          # US-14: this event's attendance by classification (shown in its drill-down).
          def by_classification(all: false)
               EventSummary.classification_breakdown(check_ins, all:)
          end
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

     # The year an admin asked for, if it is one of the offered years; otherwise the newest
     # (current) year. Shared by the event summary page and the year-end report (US-15, US-21).
     def self.choose_year(requested, years)
          years.find { |year| year.to_s == requested.to_s } || years.first
     end

     # US-14: the classification a check-in is counted under. Uses the member's classification
     # on file, matched case-insensitively; blank or unrecognized values count as "Not listed".
     def self.classification_of(member)
          value = member.classification.to_s.strip
          Member::CLASSIFICATIONS.find { |name| name.casecmp?(value) } || UNCLASSIFIED
     end

     # US-14: check-ins grouped by classification, in school-year order.
     # all: true keeps every group (used for fixed CSV columns); otherwise Graduate and
     # "Not listed" are left out when nobody in them attended.
     def self.classification_breakdown(check_ins, all: false)
          grouped = check_ins.group_by { |check_in| classification_of(check_in.member) }
          total = check_ins.size
          largest = grouped.values.map(&:size).max.to_i

          CLASSIFICATION_GROUPS.filter_map do |name|
               group = grouped.fetch(name, [])
               next if !all && group.empty? && !CORE_CLASSIFICATIONS.include?(name)

               ClassificationCount.new(
                 name:,
                 check_ins: group.size,
                 members: group.map(&:member_id).uniq.size,
                 share: total.zero? ? 0.0 : (group.size * 100.0 / total).round(1),
                 fraction: group.empty? ? 0 : (group.size.to_f / largest).round(4)
               )
          end
     end

     def label = self.class.label(school_year)
     def events_held = rows.size
     def member_attendance = rows.sum(&:member_count)
     def officer_attendance = rows.sum(&:officer_count)
     def total_attendance = member_attendance + officer_attendance
     def average_attendance
          events_held.zero? ? 0 : (total_attendance.to_f / events_held).round(1)
     end

     # US-14: every check-in at the year's held events, grouped by classification.
     def by_classification(all: false)
          self.class.classification_breakdown(rows.flat_map(&:check_ins), all:)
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
