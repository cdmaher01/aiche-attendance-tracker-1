class NormalizeRolesAndEventTypes < ActiveRecord::Migration[8.0]
  def up
    # new tables that declare static roles / event types.
    create_table :roles do |t|
      t.string :role_name, limit: 255, null: false
      t.index :role_name, unique: true
    end

    create_table :event_types do |t|
      t.string :event_type, limit: 255, null: false
      t.index :event_type, unique: true
    end
    # takes distinct roles/events types from members and events tables, respectively
    # populates the new roles and event_types tables with the distinct values.
    execute <<~SQL
      INSERT INTO roles (role_name)
      SELECT DISTINCT role FROM members WHERE role IS NOT NULL AND role <> ''
      UNION
      SELECT DISTINCT role_at_time_of_check_in FROM attendances
      WHERE role_at_time_of_check_in IS NOT NULL AND role_at_time_of_check_in <> ''
    SQL
    execute <<~SQL
      INSERT INTO event_types (event_type)
      SELECT DISTINCT event_type FROM events WHERE event_type IS NOT NULL AND event_type <> ''
    SQL

    add_reference :members, :role, foreign_key: { on_delete: :restrict }, null: true
    add_reference :events, :event_type, foreign_key: { on_delete: :restrict }, null: true
    add_reference :attendances, :role_at_check_in, foreign_key: { to_table: :roles, on_delete: :restrict }, null: true

    execute "UPDATE members SET role_id = roles.id FROM roles WHERE members.role = roles.role_name"
    execute "UPDATE events SET event_type_id = event_types.id FROM event_types WHERE events.event_type = event_types.event_type"
    execute "UPDATE attendances SET role_at_check_in_id = roles.id FROM roles WHERE attendances.role_at_time_of_check_in = roles.role_name"

    change_column_null :members, :role_id, false
    change_column_null :events, :event_type_id, false
    change_column_null :attendances, :role_at_check_in_id, false
    change_column_default :attendances, :time_of_check_in, from: nil, to: -> { "CURRENT_TIMESTAMP" }

    remove_column :members, :role, :string
    remove_column :events, :event_type, :string
    remove_column :attendances, :role_at_time_of_check_in, :string
  end

  def down
    add_column :members, :role, :string, limit: 50
    add_column :events, :event_type, :string, limit: 50
    add_column :attendances, :role_at_time_of_check_in, :string, limit: 50

    execute "UPDATE members SET role = roles.role_name FROM roles WHERE members.role_id = roles.id"
    execute "UPDATE events SET event_type = event_types.event_type FROM event_types WHERE events.event_type_id = event_types.id"
    execute "UPDATE attendances SET role_at_time_of_check_in = roles.role_name FROM roles WHERE attendances.role_at_check_in_id = roles.id"

    remove_reference :attendances, :role_at_check_in, foreign_key: { to_table: :roles }
    remove_reference :events, :event_type, foreign_key: true
    remove_reference :members, :role, foreign_key: true
    change_column_default :attendances, :time_of_check_in, from: -> { "CURRENT_TIMESTAMP" }, to: nil

    drop_table :event_types
    drop_table :roles
  end
end
