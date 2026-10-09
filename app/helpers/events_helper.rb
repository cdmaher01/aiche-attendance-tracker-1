module EventsHelper
     # Shows a dash when an optional event field is empty, so the table columns stay lined up.
     def field_or_blank(value)
          value.presence || "—"
     end

     def officers_in_charge_label(event)
          field_or_blank(event.officers.map(&:full_name).join(", "))
     end
end
