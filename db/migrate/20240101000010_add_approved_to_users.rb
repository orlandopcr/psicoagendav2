class AddApprovedToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :approved, :boolean, default: false, null: false
    add_column :users, :approved_at, :datetime
    add_index :users, :approved
  end
end
