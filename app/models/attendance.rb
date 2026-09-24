class Attendance < ApplicationRecord
  belongs_to :event
  belongs_to :member

  validates :time_of_check_in, presence: true
  validates :member_id, uniqueness: { scope: :event_id }
end