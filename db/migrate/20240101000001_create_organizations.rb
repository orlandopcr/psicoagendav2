class CreateOrganizations < ActiveRecord::Migration[7.1]
  def change
    create_table :organizations do |t|
      t.string :name, null: false
      t.string :slug
      t.text :description
      t.string :phone
      t.string :email
      t.string :website
      t.string :address
      t.string :city
      t.string :country, default: "Chile"
      t.string :primary_color, default: "#6366f1"
      t.string :secondary_color, default: "#8b5cf6"
      t.string :timezone, default: "America/Santiago"
      t.boolean :active, default: true
      t.timestamps
    end

    add_index :organizations, :slug, unique: true
    add_index :organizations, :name, unique: true
  end
end
