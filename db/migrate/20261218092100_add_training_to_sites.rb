class AddTrainingToSites < ActiveRecord::Migration[7.0]
  def change
    add_column :sites, :training, :boolean, null: false, default: false
  end
end
