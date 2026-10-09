class DashboardsController < ApplicationController
     before_action :require_login

     # GET /dashboard
     def show
          @member          = current_member
          @attended_events = current_member.attended_events.chronological
          @upcoming_events = Event.upcoming.chronological
     end
end
