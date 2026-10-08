class Api::AttendanceController < ApplicationController
  skip_before_action :verify_authenticity_token
  before_action :verify_api_key

  def create
    event = Event.find(params[:event_id])

    member = Member.find_or_initialize_by(email: params[:email])
    member.assign_attributes(
      first_name:     params[:first_name],
      last_name:      params[:last_name],
      classification: params[:classification],
      major:          params[:major]
    )
    member.save!

    Attendance.create!(
      event:                    event,
      member:                   member,
      time_of_check_in:         params[:timestamp],
      role_at_time_of_check_in: member.role
    )

    head :ok

  rescue ActiveRecord::RecordNotFound
    head :not_found
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  private

  def verify_api_key
    head :unauthorized unless request.headers["X-Api-Key"] == ENV["ATTENDANCE_API_KEY"]
  end
end