class Event < ApplicationRecord
  has_many :attendances
  has_many :attendees, through: :attendances, source: :member
  has_many :event_officers
  has_many :officers, through: :event_officers, source: :member

  validates :event_name, :event_time, presence: true

  scope :chronological, -> { order(:event_time) }
  scope :upcoming,      -> { where(event_time: Time.current..) }
end
