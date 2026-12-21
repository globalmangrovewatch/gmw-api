class AddArchivedAtToSites < ActiveRecord::Migration[7.0]
  def change
    add_column :sites, :archived_at, :datetime
    add_index :sites, :archived_at
  end
end
