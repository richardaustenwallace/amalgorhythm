class AddUniqueIndexToUsersDisplayName < ActiveRecord::Migration[8.0]
  def change
    # Case-insensitive uniqueness: "RudyPoop" and "rudypoop" collide.
    # Multiple NULLs are allowed by Postgres, so users without a
    # display name are unaffected.
    add_index :users, "LOWER(display_name)", unique: true,
      name: "index_users_on_lower_display_name"
  end
end
