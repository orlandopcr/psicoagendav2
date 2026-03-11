class AddOrganizationTypeToOrganizations < ActiveRecord::Migration[7.1]
  def change
    add_column :organizations, :organization_type, :integer, default: 0, null: false
    add_index :organizations, :organization_type
  end
end
