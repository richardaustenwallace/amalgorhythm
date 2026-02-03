# Clear existing data in development
if Rails.env.development?
  puts "Clearing existing data..."
  Vote.destroy_all
  Message.destroy_all
  Submission.destroy_all
  Round.destroy_all
  Membership.destroy_all
  League.destroy_all
  User.destroy_all
end

puts "Creating users..."

# Create 5 test users
users = [
  { email: "alice@example.com", display_name: "Alice" },
  { email: "bob@example.com", display_name: "Bob" },
  { email: "charlie@example.com", display_name: "Charlie" },
  { email: "diana@example.com", display_name: "Diana" },
  { email: "evan@example.com", display_name: "Evan" }
]

created_users = users.map do |user_attrs|
  User.create!(
    email: user_attrs[:email],
    password: "password123",
    display_name: user_attrs[:display_name]
  )
end

alice, bob, charlie, diana, evan = created_users

puts "Created #{User.count} users"

puts "Creating Test League..."

# Create Test League with Alice as admin
test_league = League.create!(
  name: "Test League",
  description: "A league for testing Amalgorhythm. Submit your favorite songs and vote on others!",
  creator: alice,
  public: false,
  points_per_voter: 10,
  bonus_for_winner: 3
)

puts "League invite code: #{test_league.invite_code}"

# Add all users as members (Alice as admin, others as members)
Membership.create!(user: alice, league: test_league, role: :admin, total_points: 0)
Membership.create!(user: bob, league: test_league, role: :member, total_points: 0)
Membership.create!(user: charlie, league: test_league, role: :member, total_points: 0)
Membership.create!(user: diana, league: test_league, role: :member, total_points: 0)
Membership.create!(user: evan, league: test_league, role: :member, total_points: 0)

puts "Added #{test_league.members.count} members to Test League"

# Create a round in VOTING phase with submissions
round = Round.create!(
  league: test_league,
  round_number: 1,
  theme: "Guilty Pleasures",
  description: "Submit a song you secretly love but wouldn't normally admit to!",
  status: :voting,
  submission_deadline: 1.day.ago,
  voting_deadline: 3.days.from_now
)

puts "Created Round 1: #{round.theme} (voting phase)"

# Add submissions from each user with real YouTube videos
submissions_data = [
  {
    user: alice,
    youtube_video_id: "dQw4w9WgXcQ",
    song_title: "Never Gonna Give You Up",
    artist_name: "Rick Astley",
    thumbnail_url: "https://i.ytimg.com/vi/dQw4w9WgXcQ/hqdefault.jpg",
    duration_seconds: 213,
    submitter_comment: "It's a classic for a reason!"
  },
  {
    user: bob,
    youtube_video_id: "Gs069dndIYk",
    song_title: "MMMBop",
    artist_name: "Hanson",
    thumbnail_url: "https://i.ytimg.com/vi/Gs069dndIYk/hqdefault.jpg",
    duration_seconds: 256,
    submitter_comment: "Don't judge me, it's catchy"
  },
  {
    user: charlie,
    youtube_video_id: "6M6samPEMpM",
    song_title: "Barbie Girl",
    artist_name: "Aqua",
    thumbnail_url: "https://i.ytimg.com/vi/6M6samPEMpM/hqdefault.jpg",
    duration_seconds: 195,
    submitter_comment: "Life in plastic, it's fantastic!"
  },
  {
    user: diana,
    youtube_video_id: "kffacxfA7G4",
    song_title: "Baby",
    artist_name: "Justin Bieber ft. Ludacris",
    thumbnail_url: "https://i.ytimg.com/vi/kffacxfA7G4/hqdefault.jpg",
    duration_seconds: 214,
    submitter_comment: "I was there from the beginning..."
  },
  {
    user: evan,
    youtube_video_id: "djV11Xbc914",
    song_title: "a]]-ha - Take On Me",
    artist_name: "a]]-ha",
    thumbnail_url: "https://i.ytimg.com/vi/djV11Xbc914/hqdefault.jpg",
    duration_seconds: 225,
    submitter_comment: "The synths get me every time"
  }
]

submissions_data.each do |data|
  Submission.create!(
    round: round,
    user: data[:user],
    youtube_video_id: data[:youtube_video_id],
    song_title: data[:song_title],
    artist_name: data[:artist_name],
    thumbnail_url: data[:thumbnail_url],
    duration_seconds: data[:duration_seconds],
    submitter_comment: data[:submitter_comment]
  )
end

puts "Created #{round.submissions.count} submissions"

puts ""
puts "=" * 50
puts "SEED DATA COMPLETE"
puts "=" * 50
puts ""
puts "Test Users (all passwords: 'password123'):"
puts "  - alice@example.com (League Admin)"
puts "  - bob@example.com"
puts "  - charlie@example.com"
puts "  - diana@example.com"
puts "  - evan@example.com"
puts ""
puts "Test League: #{test_league.name}"
puts "Invite Code: #{test_league.invite_code}"
puts ""
puts "Round 1 is in VOTING phase with 5 submissions - ready to test!"
puts ""
