class Role < ApplicationRecord
     has_many :members
     has_many :attendances, foreign_key: :role_at_check_in_id, inverse_of: :role_at_check_in

     validates :role_name, presence: true, uniqueness: true

     # US-13: Member, Admin, Officer, President first, then any other roles A→Z.
     scope :in_roster_order, -> { order(Arel.sql(Member::ROLE_RANK_SQL).asc.nulls_last, :role_name) }
end
