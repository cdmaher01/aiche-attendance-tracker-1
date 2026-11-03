class DashboardsController < ApplicationController
     before_action :require_login

     # GET /dashboard
     def show
          @member          = current_member
          @start_at        = params[:start_at]
          @end_at          = params[:end_at]
          @attended_events = filtered_attended_events
          @attendances_by_event_id = current_member.attendances.index_by(&:event_id)
          @upcoming_events = Event.upcoming.chronological
     end

  private

       def filtered_attended_events
            events = current_member.attended_events
            events = events.where("events.event_time >= ?", filter_start_time) if @start_at.present?
            events = events.where("events.event_time <= ?", filter_end_time) if @end_at.present?

            events.order(event_time: :desc)
       end

       def filter_start_time
            Date.iso8601(@start_at).beginning_of_day
       end

       def filter_end_time
            Date.iso8601(@end_at).end_of_day
       end
end
