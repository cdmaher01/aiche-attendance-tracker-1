class Role < ApplicationRecord
     has_many :members
     has_many :attendances, foreign_key: :role_at_check_in_id, inverse_of: :role_at_check_in

     validates :role_name, presence: true, uniqueness: true
end
