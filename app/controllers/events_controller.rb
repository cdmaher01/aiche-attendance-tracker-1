class EventsController < ApplicationController
  def show
    @event = Event.includes(attendances: :member).find(params[:id])
    @attendances = @event.attendances.order(:time_of_check_in)
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
