class Event < ApplicationRecord
     belongs_to :event_type
     has_many :attendances
     has_many :attendees, through: :attendances, source: :member
     has_many :event_officers
     has_many :officers, through: :event_officers, source: :member

     # US-1 AC-1.3: how many events the Events page shows at a time.
     PER_PAGE = 20

     validates :event_name, :event_time, :event_type, presence: true

     scope :chronological, -> { order(:event_time) }
     scope :upcoming,      -> { where(event_time: Time.current..) }
     scope :newest_first,  -> { order(created_at: :desc, id: :desc) }

     # Allows existing import and setup code to assign an event type by its display name.
     def event_type=(value)
          super(value.is_a?(String) ? EventType.find_or_create_by!(event_type: value) : value)
     end
end
