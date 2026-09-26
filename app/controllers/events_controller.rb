class EventsController < ApplicationController
  def show
    @event = Event.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
