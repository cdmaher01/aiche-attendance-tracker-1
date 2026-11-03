class Api::AttendanceController < ApplicationController
     skip_before_action :verify_authenticity_token
     before_action :verify_api_key

     def create
          event = Event.find(params[:id])

          member = Member.find_or_initialize_by(email: params[:email])
          member.assign_attributes(
            first_name:     params[:first_name],
            last_name:      params[:last_name],
            classification: params[:classification],
            major:          params[:major]
          )

          # role= setter handles string → Role lookup automatically
          # only set role if member is new — don't overwrite existing role
          member.role = "Member" if member.new_record?
          member.auto_created = true if member.new_record?
          member.save!

          Attendance.create!(
            event:                    event,
            member:                   member,
            time_of_check_in:         params[:timestamp],
            role_at_time_of_check_in: member.role&.role_name
          )

          head :ok

        rescue ActiveRecord::RecordNotFound
             head :not_found
        rescue ActiveRecord::RecordInvalid => e
             render json: { error: e.message }, status: :unprocessable_entity
     end

  private

       def verify_api_key
            api_key = ENV["ATTENDANCE_API_KEY"]
            provided_key = request.headers["X-Api-Key"]

            head :unauthorized unless api_key.present? && provided_key.present? &&
              ActiveSupport::SecurityUtils.secure_compare(provided_key, api_key)
       end
end
