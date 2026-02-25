class CreateServices < ActiveRecord::Migration[7.1]
  def change
    create_table :services do |t|
      t.references :organization, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.integer :duration_minutes, null: false, default: 60
      t.decimal :price, precision: 10, scale: 2
      t.string :currency, default: "CLP"
      t.string :color, default: "#6366f1"
      t.boolean :active, default: true
      t.boolean :online, default: false
      t.string :meeting_url
      t.timestamps
    end
  end
end
