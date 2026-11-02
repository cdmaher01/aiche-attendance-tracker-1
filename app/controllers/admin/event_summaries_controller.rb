module Admin
     # US-15: year-to-date event and attendance summary. Admin::BaseController blocks non-admins.
     class EventSummariesController < BaseController
          # GET /admin/event_summary(?year=2026)
          def show
               @years   = EventSummary.available_years
               @summary = EventSummary.new(school_year: chosen_year)
          end

       private

            # Only years offered in the dropdown are accepted; anything else shows the
            # current school year.
            def chosen_year
                 EventSummary.choose_year(params[:year], @years)
            end
     end
end
