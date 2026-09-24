class Member < ApplicationRecord
  has_many :attendances
  has_many :attended_events, through: :attendances, source: :event
  has_many :event_officers
  has_many :officer_events, through: :event_officers, source: :event

  validates :first_name, :last_name, :email, presence: true
  validates :email, uniqueness: true
end