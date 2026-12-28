class ConvertWidgetIndicatorsToStringsAndAddBlueCarbonUnit < ActiveRecord::Migration[7.0]
  def up
    convert_enum_column_to_string :tree_heights, :indicator, "avg"
    convert_enum_column_to_string :aboveground_biomasses, :indicator, "total"

    execute "DROP TYPE tree_heights_indicators"
    execute "DROP TYPE aboveground_biomasses_indicators"

    add_column :blue_carbons, :unit, :string, default: "CO2e", null: false
  end

  def down
    remove_column :blue_carbons, :unit

    execute "CREATE TYPE tree_heights_indicators AS ENUM ('0-5', '5-10', '10-15', '15-20', '20-65', 'avg')"
    execute "CREATE TYPE aboveground_biomasses_indicators AS ENUM ('total', 'avg', '0-50', '50-100', '100-150', '150-250', '250-1500')"

    convert_string_column_to_enum :tree_heights, :indicator, "tree_heights_indicators", "avg"
    convert_string_column_to_enum :aboveground_biomasses, :indicator, "aboveground_biomasses_indicators", "total"
  end

  private

  def convert_enum_column_to_string(table, column, default)
    execute <<~SQL
      ALTER TABLE #{table} ALTER COLUMN #{column} DROP DEFAULT;
      ALTER TABLE #{table} ALTER COLUMN #{column} TYPE character varying USING #{column}::text;
      ALTER TABLE #{table} ALTER COLUMN #{column} SET DEFAULT '#{default}';
    SQL
  end

  def convert_string_column_to_enum(table, column, enum_type, default)
    execute <<~SQL
      ALTER TABLE #{table} ALTER COLUMN #{column} DROP DEFAULT;
      ALTER TABLE #{table} ALTER COLUMN #{column} TYPE #{enum_type} USING #{column}::#{enum_type};
      ALTER TABLE #{table} ALTER COLUMN #{column} SET DEFAULT '#{default}';
    SQL
  end
end
