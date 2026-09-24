class CreateAicheCoreTables < ActiveRecord::Migration[8.0]
  def change
    create_table :members do |t|
      t.string :first_name, limit: 100, null: false
      t.string :last_name, limit: 100, null: false
      t.string :email, limit: 255, null: false
      t.string :role, limit: 50
      t.string :classification, limit: 50
      t.string :major, limit: 100

      t.index :email, unique: true
    end

    create_table :events do |t|
      t.string :event_name, limit: 150, null: false
      t.string :event_location, limit: 255
      t.text :event_info
      t.datetime :event_time, null: false
      t.string :event_type, limit: 50
    end

    create_table :attendances do |t|
      t.references :event, null: false, foreign_key: { on_delete: :cascade }
      t.references :member, null: false, foreign_key: { on_delete: :cascade }
      t.datetime :time_of_check_in, null: false
      t.string :role_at_time_of_check_in, limit: 50

      t.index [ :member_id, :event_id ], unique: true
    end

    create_table :event_officers, primary_key: [ :member_id, :event_id ] do |t|
      t.references :member, null: false, foreign_key: { on_delete: :cascade }
      t.references :event, null: false, foreign_key: { on_delete: :cascade }
    end
  end
end