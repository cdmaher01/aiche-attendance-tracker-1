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

  # --- US-13: admin roster search, filters, sort orders, and 4-letter major codes ---
  CLASSIFICATIONS = %w[Freshman Sophomore Junior Senior Graduate].freeze
  ROLE_ORDER      = %w[Member Admin Officer President].freeze
  MAJOR_FORMAT    = /\A[A-Z]{4}\z/
  MAJOR_ERROR     = "must be exactly 4 letters, like CHEN".freeze

  # Majors are stored as 4-letter codes in capitals (" chen " -> "CHEN"); blank means none on file.
  normalizes :major, with: ->(value) { value.strip.upcase.presence }
  validates :major, allow_nil: true, format: { with: MAJOR_FORMAT, message: MAJOR_ERROR }

  # Ranks a value by its position in a list (case-insensitive); values not in the list rank NULL.
  def self.rank_sql(column, values)
    whens = values.each_with_index.map { |value, rank| "WHEN '#{value.downcase}' THEN #{rank}" }
    "CASE LOWER(#{column}) #{whens.join(" ")} END".freeze
  end
  private_class_method :rank_sql

  ROLE_RANK_SQL = rank_sql("roles.role_name", ROLE_ORDER)

  # Sortable roster columns -> the SQL each one sorts by. Only these keys are ever used.
  ROSTER_SORT_SQL = {
    "last_name"      => "LOWER(members.last_name)",
    "first_name"     => "LOWER(members.first_name)",
    "email"          => "LOWER(members.email)",
    "role"           => ROLE_RANK_SQL,
    "major"          => "members.major",
    "classification" => rank_sql("members.classification", CLASSIFICATIONS)
  }.freeze
  ROSTER_SORTS = ROSTER_SORT_SQL.keys.freeze

  # Case-insensitive partial match on first name, last name, full name, or email.
  # % and _ are escaped so they are searched literally.
  def self.roster_search(term)
    term = term.to_s.strip
    return all if term.empty?

    pattern = "%#{sanitize_sql_like(term)}%"
    where("members.first_name ILIKE :pattern OR members.last_name ILIKE :pattern " \
          "OR members.email ILIKE :pattern " \
          "OR CONCAT(members.first_name, ' ', members.last_name) ILIKE :pattern", pattern:)
  end

  def self.with_classification(value)
    value = value.to_s.strip
    value.empty? ? all : where("LOWER(members.classification) = ?", value.downcase)
  end

  def self.with_role(value)
    value = value.to_s.strip
    value.empty? ? all : joins(:role).where("LOWER(roles.role_name) = ?", value.downcase)
  end

  def self.with_major(value)
    value = value.to_s.strip
    value.empty? ? all : where(major: value.upcase)
  end

  # Sorts by one roster column (unknown columns fall back to last name). Blank values always go
  # last; ties are broken by last name, then first name.
  def self.roster_sorted(column, direction)
    column = ROSTER_SORTS.include?(column) ? column : "last_name"
    sql      = Arel.sql(ROSTER_SORT_SQL.fetch(column))
    ordering = direction.to_s == "desc" ? sql.desc : sql.asc
    scope    = column == "role" ? joins(:role) : all

    scope.order(ordering.nulls_last)
         .order(Arel.sql("LOWER(members.last_name)"), Arel.sql("LOWER(members.first_name)"), :id)
  end
end
