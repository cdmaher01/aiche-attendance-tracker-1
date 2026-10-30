module Admin
     # US-26 member roster, extended by US-13: case-insensitive search, filters, a sort button on
     # every column, and a per-member attendance page. Admin::BaseController limits it to admins.
     class RosterController < BaseController
          FILTER_KEYS = %i[name classification role major sort direction].freeze

          # GET /admin/roster
          def index
               @filters = roster_filters
               @members = Member.includes(:role)
                                .roster_search(@filters[:name])
                                .with_classification(@filters[:classification])
                                .with_role(@filters[:role])
                                .with_major(@filters[:major])
                                .roster_sorted(@filters[:sort], @filters[:direction])
                                .load
               @roles  = Role.in_roster_order.pluck(:role_name)
               @majors = Member.where.not(major: nil).distinct.order(:major).pluck(:major)
          end

          # GET /admin/roster/:id
          # US-13: one member's attendance, newest event first.
          def show
               @member = Member.includes(:role).find(params[:id])
               @attendances = @member.attendances.joins(:event).includes(:event, :role_at_check_in)
                                     .order(Event.arel_table[:event_time].desc).load
             rescue ActiveRecord::RecordNotFound
                  head :not_found
          end

       private

            # Read-only filter values; anything that isn't a plain string (e.g. name[]=x) is ignored.
            def roster_filters
                 FILTER_KEYS.index_with { |key|
         params[key].is_a?(String) ? params[key] : nil }.with_indifferent_access
            end
     end
end
