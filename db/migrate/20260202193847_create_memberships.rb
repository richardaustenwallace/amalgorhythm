class CreateMemberships < ActiveRecord::Migration[7.2]
  def change
    create_table :memberships do |t|
      t.references :user, null: false, foreign_key: true
      t.references :league, null: false, foreign_key: true
      t.integer :role, default: 0
      t.integer :total_points, default: 0

      t.timestamps
    end

    add_index :memberships, [ :user_id, :league_id ], unique: true
  end
end
