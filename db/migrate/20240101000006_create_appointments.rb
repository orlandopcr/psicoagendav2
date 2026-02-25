class CreateAppointments < ActiveRecord::Migration[7.1]
  def change
    create_table :appointments do |t|
      t.references :professional, null: false, foreign_key: { to_table: :users }
      t.references :patient, null: false, foreign_key: { to_table: :users }
      t.references :service, null: false, foreign_key: true
      t.references :organization, null: false, foreign_key: true
      t.datetime :start_at, null: false
      t.datetime :end_at, null: false
      t.integer :status, default: 0, null: false
      t.text :patient_notes
      t.text :professional_notes
      t.text :cancellation_reason
      t.string :google_event_id
      t.string :meeting_url
      t.timestamps
    end

    add_index :appointments, [:professional_id, :start_at]
    add_index :appointments, [:patient_id, :start_at]
    add_index :appointments, :status
    add_index :appointments, :start_at
  end
end
