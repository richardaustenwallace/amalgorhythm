class AddYoutubePlaylistToRounds < ActiveRecord::Migration[8.1]
  def change
    add_column :rounds, :youtube_playlist_id, :string
    add_column :rounds, :youtube_playlist_url, :string
  end
end
