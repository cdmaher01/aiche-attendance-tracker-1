class Attendance < ApplicationRecord
     belongs_to :event
     belongs_to :member
     belongs_to :role_at_check_in, class_name: "Role"

     validates :time_of_check_in, :role_at_check_in, presence: true
     validates :member_id, uniqueness: { scope: :event_id }

     # Keeps existing attendance import data compatible with the normalized role.
     def role_at_time_of_check_in
          role_at_check_in&.role_name
     end

     def role_at_time_of_check_in=(value)
          self.role_at_check_in = value.is_a?(String) ? Role.find_or_create_by!(role_name: value) : value
     end
end
