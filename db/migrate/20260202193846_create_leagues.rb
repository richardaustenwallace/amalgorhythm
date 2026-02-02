class CreateLeagues < ActiveRecord::Migration[7.2]
  def change
    create_table :leagues do |t|
      t.string :name
      t.text :description
      t.string :invite_code
      t.boolean :public, default: false
      t.integer :rounds_count, default: 10
      t.integer :points_per_voter, default: 10
      t.integer :bonus_for_winner, default: 3
      t.references :creator, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end
    add_index :leagues, :invite_code, unique: true
  end
end
