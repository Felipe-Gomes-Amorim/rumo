class AddRoleAndTeamToUsers < ActiveRecord::Migration[8.1]
  def change
    # Existing and new users start as plain members; only an admin promotes them.
    add_column :users, :role, :string, null: false, default: "member"
    # Nullable: someone who just signed up has no team until an admin assigns one.
    add_reference :users, :team, foreign_key: true
  end
end
