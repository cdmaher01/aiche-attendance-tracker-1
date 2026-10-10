class AddAutoCreatedToMembers < ActiveRecord::Migration[8.0]
  def change
    add_column :members, :auto_created, :boolean, default: false, null: false
  end
end
