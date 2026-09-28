class Member < ApplicationRecord
  belongs_to :role
  has_many :attendances
  has_many :attended_events, through: :attendances, source: :event
  has_many :event_officers
  has_many :officer_events, through: :event_officers, source: :event

  validates :first_name, :last_name, :email, :role, presence: true
  validates :email, uniqueness: true

  # Role names that get the admin view. Change here only.
  ADMIN_ROLES = %w[President Admin].freeze

  # Store and look up emails in one canonical form so Google's casing never matters.
  normalizes :email, with: ->(email) { email.strip.downcase }

  # Returns the Member for a verified Google account, or nil if they aren't registered.
  # (omniauth-google-oauth2 only sets info.email when Google has verified it.)
  def self.find_for_google(auth)
    email = auth&.info&.email
    return if email.blank?

    find_by(email: email)
  end

  def admin?
    ADMIN_ROLES.include?(role&.role_name)
  end

  # Allows existing import and setup code to assign a role by its display name.
  def role=(value)
    super(value.is_a?(String) ? value.presence && Role.find_or_create_by!(role_name: value) : value)
  end

  def full_name
    "#{first_name} #{last_name}"
  end
end
