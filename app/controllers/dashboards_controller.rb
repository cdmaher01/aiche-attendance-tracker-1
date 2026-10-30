class DashboardsController < ApplicationController
     before_action :require_login

     # GET /dashboard
     def show
          @member          = current_member
          @start_at        = params[:start_at]
          @end_at          = params[:end_at]
          @attended_events = current_member.attended_events
          @attended_events = @attended_events.where("events.event_time >= ?",
   Time.zone.parse(@start_at)) if @start_at.present?
          @attended_events = @attended_events.where("events.event_time <= ?",
   Time.zone.parse(@end_at)) if @end_at.present?
          @attended_events = @attended_events.order(event_time: :desc)
          @attendances_by_event_id = current_member.attendances.index_by(&:event_id)
          @upcoming_events = Event.upcoming.chronological
     end
end
