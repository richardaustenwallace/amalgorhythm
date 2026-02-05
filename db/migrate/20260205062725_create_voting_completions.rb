class CreateVotingCompletions < ActiveRecord::Migration[8.1]
  def change
    create_table :voting_completions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :round, null: false, foreign_key: true
      t.datetime :completed_at

      t.timestamps
    end

    add_index :voting_completions, [:user_id, :round_id], unique: true
  end
end
