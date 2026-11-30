class CreateCheckIns < ActiveRecord::Migration[8.1]
  def change
    create_table :check_ins do |t|
      # index: false here because the composite index below already covers key_result_id.
      t.references :key_result, null: false, foreign_key: true, index: false
      t.references :user, null: false, foreign_key: true
      t.decimal :value, precision: 12, scale: 2, null: false
      t.text :comment
      t.date :checked_on, null: false

      t.timestamps
    end
    # Serves "the latest check-in of this key result" and "the history of this key result".
    add_index :check_ins, [ :key_result_id, :checked_on ]
  end
end
