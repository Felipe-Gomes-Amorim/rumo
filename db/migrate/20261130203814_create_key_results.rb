class CreateKeyResults < ActiveRecord::Migration[8.1]
  def change
    create_table :key_results do |t|
      t.references :objective, null: false, foreign_key: true
      t.string :title, null: false
      # decimal, not float: exact values (12 digits, 2 after the comma), no binary rounding errors.
      t.decimal :start_value, precision: 12, scale: 2, null: false
      t.decimal :target_value, precision: 12, scale: 2, null: false
      t.decimal :current_value, precision: 12, scale: 2, null: false
      t.string :unit

      t.timestamps
    end
    # Progress divides by (target - start), so they can never be equal.
    add_check_constraint :key_results, "target_value <> start_value", name: "key_results_target_differs_from_start"
  end
end
