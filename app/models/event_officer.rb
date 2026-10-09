class EventOfficer < ApplicationRecord
     self.primary_key = [ :member_id, :event_id ]

     belongs_to :member
     belongs_to :event
end
