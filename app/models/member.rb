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
          return super(value) unless value.is_a?(String)

          super(value.presence && Role.find_or_create_by!(role_name: value))
     end

     def full_name
          "#{first_name} #{last_name}"
     end

     # --- US-15 AC-15.4 / AC-15.5: classification and major rules ---
     # Both are optional, but when given they must be valid. Values are saved in one standard form
     # ("  junior " -> "Junior", " chen " -> "CHEN") so filters and summaries group them correctly.
     CLASSIFICATIONS = %w[Freshman Sophomore Junior Senior Graduate].freeze
     MAJOR_FORMAT = /\A[A-Z]{4}\z/
     CLASSIFICATION_ERROR = "must be one of: #{CLASSIFICATIONS.join(', ')}".freeze
     MAJOR_ERROR = "must be exactly 4 letters, like CHEN".freeze

     normalizes :classification, with: ->(value) { value.strip.capitalize.presence }
     normalizes :major,          with: ->(value) { value.strip.upcase.presence }

     validates :classification, allow_nil: true,
                                inclusion: { in: CLASSIFICATIONS, message: CLASSIFICATION_ERROR }
     validates :major, allow_nil: true, format: { with: MAJOR_FORMAT, message: MAJOR_ERROR }
end
