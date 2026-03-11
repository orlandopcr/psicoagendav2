class AddSpecialtyToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :specialty, :string
    add_index :users, :specialty
  end
end
