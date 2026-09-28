class Event < ApplicationRecord
  has_many :attendances
  has_many :attendees, through: :attendances, source: :member
  has_many :event_officers
  has_many :officers, through: :event_officers, source: :member

  # US-1 AC-1.3: how many events the Events page shows at a time.
  PER_PAGE = 20

  validates :event_name, :event_time, presence: true

  scope :chronological, -> { order(:event_time) }
  scope :upcoming,      -> { where(event_time: Time.current..) }
  scope :newest_first,  -> { order(created_at: :desc, id: :desc) }
end
