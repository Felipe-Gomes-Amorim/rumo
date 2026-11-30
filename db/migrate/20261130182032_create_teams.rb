class CreateTeams < ActiveRecord::Migration[8.1]
  def change
    create_table :teams do |t|
      t.string :name, null: false

      t.timestamps
    end
    # Index on lower(name): the database itself rejects "Produto" and "PRODUTO" as duplicates.
    add_index :teams, "lower(name)", unique: true, name: "index_teams_on_lower_name"
  end
end
