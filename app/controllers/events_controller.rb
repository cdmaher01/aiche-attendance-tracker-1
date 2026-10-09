class EventsController < ApplicationController
     before_action :require_login, only: :index

     # Sort options for the Events page (US-1 AC-1.4). The first one is the default (US-2 AC-2.2).
     SORT_OPTIONS = [ [ "Newest added", "newest" ], [ "Event date", "date" ],
   [ "Event type", "type" ] ].freeze

     # GET /events
     # Every event, 20 at a time, in a scrolling table (US-1, US-2).
     def index
          @sort = SORT_OPTIONS.map(&:last).include?(params[:sort]) ? params[:sort] : "newest"
          @type = params[:type].presence
          @officer_id = params[:officer_id].presence
          @filters = { sort: @sort, type: @type, officer_id: @officer_id }.compact

          events = Event.includes(:officers, :event_type)

          # Filters (US-1 AC-1.4)
          if @type
               events = events.joins(:event_type).where(event_types: { event_type: @type })
          end
          if @officer_id
               officer = Member.find_by(id: @officer_id)
               events = officer ? events.where(id: officer.officer_event_ids) : Event.none
          end

          # Sorting (US-1 AC-1.4, US-2 AC-2.2)
          events = case @sort
          when "date" then events.chronological
          when "type" then events.joins(:event_type).order("event_types.event_type", :event_time)
          else events.newest_first
          end

          # Pages of 20 (US-1 AC-1.3). Bad page numbers go to the nearest real page.
          @total_count = events.count
          @total_pages = (@total_count / Event::PER_PAGE.to_f).ceil
          @total_pages = 1 if @total_pages < 1
          @page = params[:page].to_i
          @page = 1 if @page < 1
          @page = @total_pages if @page > @total_pages
          @events = events.offset((@page - 1) * Event::PER_PAGE).limit(Event::PER_PAGE)

          # Choices for the sort and filter drop-downs
          @sort_options = SORT_OPTIONS
          @event_types = EventType.order(:event_type).pluck(:event_type)
          @officers = Member.joins(:event_officers).distinct.order(:first_name, :last_name)
     end

     # GET /events/:id (US-20)
     def show
          @event = Event.includes(attendances: :member).find(params[:id])
          @attendances = @event.attendances.order(:time_of_check_in)
          @show_attendance = current_member&.admin?
        rescue ActiveRecord::RecordNotFound
             head :not_found
     end
end
