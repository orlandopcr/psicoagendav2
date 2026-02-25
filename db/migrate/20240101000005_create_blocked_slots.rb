class CreateBlockedSlots < ActiveRecord::Migration[7.1]
  def change
    create_table :blocked_slots do |t|
      t.references :user, null: false, foreign_key: true
      t.datetime :start_at, null: false
      t.datetime :end_at, null: false
      t.string :reason
      t.timestamps
    end
  end
end
