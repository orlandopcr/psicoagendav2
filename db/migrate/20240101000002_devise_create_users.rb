class DeviseCreateUsers < ActiveRecord::Migration[7.1]
  def change
    create_table :users do |t|
      ## Database authenticatable
      t.string :email,              null: false, default: ""
      t.string :encrypted_password, null: false, default: ""

      ## Recoverable
      t.string   :reset_password_token
      t.datetime :reset_password_sent_at

      ## Rememberable
      t.datetime :remember_created_at

      ## Trackable
      t.integer  :sign_in_count, default: 0, null: false
      t.datetime :current_sign_in_at
      t.datetime :last_sign_in_at
      t.string   :current_sign_in_ip
      t.string   :last_sign_in_ip

      ## Confirmable
      t.string   :confirmation_token
      t.datetime :confirmed_at
      t.datetime :confirmation_sent_at
      t.string   :unconfirmed_email

      ## Custom fields
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :phone
      t.integer :role, default: 0, null: false
      t.boolean :active, default: true
      t.string :timezone, default: "America/Santiago"

      ## Organization
      t.references :organization, foreign_key: true

      ## Google OAuth
      t.string :google_uid
      t.string :google_access_token
      t.string :google_refresh_token
      t.datetime :google_token_expires_at
      t.boolean :google_calendar_sync, default: false

      t.timestamps null: false
    end

    add_index :users, :email,                unique: true
    add_index :users, :reset_password_token, unique: true
    add_index :users, :confirmation_token,   unique: true
    add_index :users, :google_uid
    add_index :users, :role
  end
end
