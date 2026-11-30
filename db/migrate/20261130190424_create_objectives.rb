class CreateObjectives < ActiveRecord::Migration[8.1]
  def change
    create_table :objectives do |t|
      t.string :title, null: false
      t.text :description
      t.date :starts_on, null: false
      t.date :ends_on, null: false
      t.string :status, null: false, default: "draft"
      # The owner is a User: without to_table, Rails would look for an "owners" table.
      t.references :owner, null: false, foreign_key: { to_table: :users }
      t.references :team, null: false, foreign_key: true

      t.timestamps
    end
    # The database itself rejects a period that ends before it starts.
    add_check_constraint :objectives, "ends_on >= starts_on", name: "objectives_period_order"
  end
end
