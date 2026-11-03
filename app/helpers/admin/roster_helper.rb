module Admin::RosterHelper
     # US-13: roster columns, in display order, with the sort key each sort button uses.
     ROSTER_COLUMNS = [
       [ "Last name", "last_name" ], [ "First name", "first_name" ], [ "Email", "email" ],
       [ "Role", "role" ], [ "Major", "major" ], [ "Classification", "classification" ]
     ].freeze

     def roster_sort_column(filters)
          Member::ROSTER_SORTS.include?(filters[:sort]) ? filters[:sort] : "last_name"
     end

     def roster_sort_descending?(filters)
          filters[:direction] == "desc"
     end

     # Sort button for one column. Clicking an inactive column sorts it in its natural order;
     # clicking the active column flips the direction. Search and filters are kept.
     def roster_sort_link(label, column, filters)
          active    = roster_sort_column(filters) == column
          direction = active && !roster_sort_descending?(filters) ? "desc" : "asc"
          query     = filters.to_h.merge("sort" => column, "direction" => direction).compact_blank
          arrow     = tag.span(roster_sort_descending?(filters) ? "▼" : "▲",
      aria: { hidden: true }) if active

          link_to admin_roster_index_path(query), class: "sort-link", data: { sort: column },
                                                  title: "Sort by #{label.downcase}" do
               safe_join([ label, arrow ].compact, " ")
          end
     end

     def roster_aria_sort(column, filters)
          return "none" unless roster_sort_column(filters) == column

          roster_sort_descending?(filters) ? "descending" : "ascending"
     end

     def roster_value(value)
          value.presence || "—"
     end
end
