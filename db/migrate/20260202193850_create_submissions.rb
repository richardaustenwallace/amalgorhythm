class CreateSubmissions < ActiveRecord::Migration[7.2]
  def change
    create_table :submissions do |t|
      t.references :round, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :youtube_video_id
      t.string :song_title
      t.string :artist_name
      t.string :thumbnail_url
      t.integer :duration_seconds
      t.text :submitter_comment
      t.integer :points_received, default: 0

      t.timestamps
    end

    add_index :submissions, [ :round_id, :user_id ], unique: true
  end
end
