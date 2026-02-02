class CreateRounds < ActiveRecord::Migration[7.2]
  def change
    create_table :rounds do |t|
      t.references :league, null: false, foreign_key: true
      t.integer :round_number
      t.string :theme
      t.text :description
      t.integer :status
      t.datetime :submission_deadline
      t.datetime :voting_deadline

      t.timestamps
    end
  end
end
