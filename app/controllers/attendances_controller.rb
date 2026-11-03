class AttendancesController < ApplicationController
     before_action :require_admin

     def create
          @event = Event.find(params[:event_id])

          member = Member.find_or_initialize_by(email: params[:email].strip.downcase)

          if member.new_record?
               member.assign_attributes(
                 first_name:     params[:first_name],
                 last_name:      params[:last_name],
                 classification: params[:classification],
                 major:          params[:major],
                 role:           "Member",
                 auto_created:   true
               )
               member.save!
          end

          attendance = Attendance.find_or_initialize_by(event: @event, member: member)

          if attendance.new_record?
               attendance.time_of_check_in         = Time.current
               attendance.role_at_time_of_check_in = member.role&.role_name
               attendance.save!
               redirect_to event_path(@event), notice: "#{member.full_name} added to attendance."
          else
               redirect_to event_path(@event),
      alert: "#{member.full_name} is already recorded for this event."
          end

        rescue ActiveRecord::RecordInvalid => e
             redirect_to event_path(Event.find(params[:event_id])), alert: "Error: #{e.message}"
     end

     def destroy
          @attendance = Attendance.find(params[:id])
          @event = @attendance.event
          @attendance.destroy
          redirect_to event_path(@event), notice: "Attendee removed successfully."
     end
end
