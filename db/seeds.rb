# Skip if seed data already exists (makes it safe to run multiple times)
if League.exists?(name: "Test League")
  puts "Seed data already exists, skipping..."
else

# Clear existing data in development
if Rails.env.development?
  puts "Clearing existing data..."
  VotingCompletion.destroy_all
  Vote.destroy_all
  Message.destroy_all
  Submission.destroy_all
  Round.destroy_all
  Membership.destroy_all
  League.destroy_all
  User.destroy_all
end

# Clean up any partial seed data (for production where full clear doesn't happen)
User.where(email: %w[alice@example.com bob@example.com charlie@example.com diana@example.com evan@example.com]).destroy_all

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
Membership.create!(user: alice, league: test_league, role: :admin)
Membership.create!(user: bob, league: test_league, role: :member)
Membership.create!(user: charlie, league: test_league, role: :member)
Membership.create!(user: diana, league: test_league, role: :member)
Membership.create!(user: evan, league: test_league, role: :member)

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

# ============================================
# League 2: "Throwback Jams" - has a COMPLETED round
# ============================================
puts "\nCreating Throwback Jams League..."

throwback_league = League.create!(
  name: "Throwback Jams",
  description: "A league for 90s and 2000s nostalgia. Every round is a trip down memory lane!",
  creator: bob,
  public: false,
  points_per_voter: 10,
  bonus_for_winner: 3
)

# Add members
Membership.create!(user: bob, league: throwback_league, role: :admin, total_points: 15)
Membership.create!(user: alice, league: throwback_league, role: :member, total_points: 8)
Membership.create!(user: charlie, league: throwback_league, role: :member, total_points: 12)
Membership.create!(user: diana, league: throwback_league, role: :member, total_points: 5)

# Completed Round
completed_round = Round.create!(
  league: throwback_league,
  round_number: 1,
  theme: "One Hit Wonders",
  description: "Songs by artists who never quite matched the success of their big hit",
  status: :completed,
  submission_deadline: 2.weeks.ago,
  voting_deadline: 1.week.ago
)

throwback_submissions = [
  { user: bob, youtube_video_id: "rog8ou-ZepE", song_title: "Tainted Love", artist_name: "Soft Cell", points: 6 },
  { user: alice, youtube_video_id: "iPUmE-tne5U", song_title: "Torn", artist_name: "Natalie Imbruglia", points: 4 },
  { user: charlie, youtube_video_id: "6NXnxTNIWkc", song_title: "Video Killed the Radio Star", artist_name: "The Buggles", points: 8 },
  { user: diana, youtube_video_id: "FTQbiNvZqaY", song_title: "Africa", artist_name: "Toto", points: 2 }
]

throwback_submissions.each do |data|
  Submission.create!(
    round: completed_round,
    user: data[:user],
    youtube_video_id: data[:youtube_video_id],
    song_title: data[:song_title],
    artist_name: data[:artist_name],
    thumbnail_url: "https://i.ytimg.com/vi/#{data[:youtube_video_id]}/hqdefault.jpg",
    duration_seconds: 200 + rand(100),
    submitter_comment: nil,
    points_received: data[:points]
  )
end

puts "Created Throwback Jams with 1 COMPLETED round"

# ============================================
# League 3: "Indie Discoveries" - has a round in VOTING ready to finalize
# ============================================
puts "\nCreating Indie Discoveries League..."

indie_league = League.create!(
  name: "Indie Discoveries",
  description: "Share your favorite underground and indie tracks",
  creator: charlie,
  public: false,
  points_per_voter: 15,
  bonus_for_winner: 5
)

Membership.create!(user: charlie, league: indie_league, role: :admin)
Membership.create!(user: alice, league: indie_league, role: :member)
Membership.create!(user: bob, league: indie_league, role: :member)
Membership.create!(user: evan, league: indie_league, role: :member)

# Round ready to be finalized (voting complete)
voting_complete_round = Round.create!(
  league: indie_league,
  round_number: 1,
  theme: "Hidden Gems",
  description: "Songs with under 1 million plays that deserve more attention",
  status: :voting,
  submission_deadline: 5.days.ago,
  voting_deadline: 1.day.ago
)

indie_submissions = [
  { user: charlie, youtube_video_id: "8UVNT4wvIGY", song_title: "Somebody That I Used to Know", artist_name: "Gotye" },
  { user: alice, youtube_video_id: "hLQl3WQQoQ0", song_title: "Creep", artist_name: "Radiohead" },
  { user: bob, youtube_video_id: "VGvHnDeS12o", song_title: "Electric Feel", artist_name: "MGMT" },
  { user: evan, youtube_video_id: "qQkBeOisNM0", song_title: "Little Talks", artist_name: "Of Monsters and Men" }
]

indie_subs = indie_submissions.map do |data|
  Submission.create!(
    round: voting_complete_round,
    user: data[:user],
    youtube_video_id: data[:youtube_video_id],
    song_title: data[:song_title],
    artist_name: data[:artist_name],
    thumbnail_url: "https://i.ytimg.com/vi/#{data[:youtube_video_id]}/hqdefault.jpg",
    duration_seconds: 200 + rand(100),
    submitter_comment: nil,
    points_received: 0
  )
end

# Add votes - everyone has voted
[
  { voter: charlie, votes: { alice => 5, bob => 7, evan => 3 } },
  { voter: alice, votes: { charlie => 4, bob => 6, evan => 5 } },
  { voter: bob, votes: { charlie => 8, alice => 4, evan => 3 } },
  { voter: evan, votes: { charlie => 6, alice => 5, bob => 4 } }
].each do |vote_data|
  vote_data[:votes].each do |submitter, points|
    submission = indie_subs.find { |s| s.user == submitter }
    Vote.create!(user: vote_data[:voter], submission: submission, points: points)
    submission.increment!(:points_received, points)
  end
end

puts "Created Indie Discoveries with 1 round in VOTING (ready to finalize)"

# ============================================
# League 4: "Rock Classics" - multiple rounds at different stages
# ============================================
puts "\nCreating Rock Classics League..."

rock_league = League.create!(
  name: "Rock Classics",
  description: "From classic rock to modern alternative - if it rocks, it belongs here",
  creator: diana,
  public: true,
  points_per_voter: 12,
  bonus_for_winner: 4
)

Membership.create!(user: diana, league: rock_league, role: :admin, total_points: 22)
Membership.create!(user: alice, league: rock_league, role: :member, total_points: 18)
Membership.create!(user: bob, league: rock_league, role: :member, total_points: 25)
Membership.create!(user: charlie, league: rock_league, role: :member, total_points: 15)
Membership.create!(user: evan, league: rock_league, role: :member, total_points: 20)

# Completed Round 1
rock_round1 = Round.create!(
  league: rock_league,
  round_number: 1,
  theme: "Guitar Solos",
  description: "Songs with epic guitar solos that make you air guitar",
  status: :completed,
  submission_deadline: 3.weeks.ago,
  voting_deadline: 2.weeks.ago
)

[
  { user: diana, youtube_video_id: "1w7OgIMMRc4", song_title: "Sweet Child O' Mine", artist_name: "Guns N' Roses", points: 9 },
  { user: alice, youtube_video_id: "tAGnKpE4NCI", song_title: "Stairway to Heaven", artist_name: "Led Zeppelin", points: 11 },
  { user: bob, youtube_video_id: "pAgnJDJN4VA", song_title: "Bohemian Rhapsody", artist_name: "Queen", points: 12 },
  { user: charlie, youtube_video_id: "6SFNW5F8K9Y", song_title: "Comfortably Numb", artist_name: "Pink Floyd", points: 8 },
  { user: evan, youtube_video_id: "l482T0yNkeo", song_title: "Eruption", artist_name: "Van Halen", points: 8 }
].each do |data|
  Submission.create!(
    round: rock_round1,
    user: data[:user],
    youtube_video_id: data[:youtube_video_id],
    song_title: data[:song_title],
    artist_name: data[:artist_name],
    thumbnail_url: "https://i.ytimg.com/vi/#{data[:youtube_video_id]}/hqdefault.jpg",
    duration_seconds: 250 + rand(150),
    points_received: data[:points]
  )
end

# Completed Round 2
rock_round2 = Round.create!(
  league: rock_league,
  round_number: 2,
  theme: "Power Ballads",
  description: "Emotional rock songs that build to an epic climax",
  status: :completed,
  submission_deadline: 2.weeks.ago,
  voting_deadline: 1.week.ago
)

[
  { user: diana, youtube_video_id: "WXzFR2H4voc", song_title: "November Rain", artist_name: "Guns N' Roses", points: 10 },
  { user: alice, youtube_video_id: "j7lp3RhzfgI", song_title: "Dream On", artist_name: "Aerosmith", points: 7 },
  { user: bob, youtube_video_id: "3p_xAToFzck", song_title: "Nothing Else Matters", artist_name: "Metallica", points: 11 },
  { user: charlie, youtube_video_id: "Soa3gO7tL-c", song_title: "Every Rose Has Its Thorn", artist_name: "Poison", points: 6 },
  { user: evan, youtube_video_id: "1k8craCGpgs", song_title: "Don't Stop Believin'", artist_name: "Journey", points: 14 }
].each do |data|
  Submission.create!(
    round: rock_round2,
    user: data[:user],
    youtube_video_id: data[:youtube_video_id],
    song_title: data[:song_title],
    artist_name: data[:artist_name],
    thumbnail_url: "https://i.ytimg.com/vi/#{data[:youtube_video_id]}/hqdefault.jpg",
    duration_seconds: 280 + rand(120),
    points_received: data[:points]
  )
end

# Round 3 in voting
rock_round3 = Round.create!(
  league: rock_league,
  round_number: 3,
  theme: "90s Alternative",
  description: "The golden age of alternative rock",
  status: :voting,
  submission_deadline: 4.days.ago,
  voting_deadline: 2.days.from_now
)

rock3_submissions = [
  { user: diana, youtube_video_id: "vabnZ9-ex7o", song_title: "Smells Like Teen Spirit", artist_name: "Nirvana" },
  { user: alice, youtube_video_id: "tkbgtVFlyCQ", song_title: "Zombie", artist_name: "The Cranberries" },
  { user: bob, youtube_video_id: "RbtPXFlZlHg", song_title: "Killing in the Name", artist_name: "Rage Against the Machine" },
  { user: charlie, youtube_video_id: "n4zRe_wvJw8", song_title: "Black Hole Sun", artist_name: "Soundgarden" },
  { user: evan, youtube_video_id: "3qVPNONdF58", song_title: "Basket Case", artist_name: "Green Day" }
]

rock3_subs = rock3_submissions.map do |data|
  Submission.create!(
    round: rock_round3,
    user: data[:user],
    youtube_video_id: data[:youtube_video_id],
    song_title: data[:song_title],
    artist_name: data[:artist_name],
    thumbnail_url: "https://i.ytimg.com/vi/#{data[:youtube_video_id]}/hqdefault.jpg",
    duration_seconds: 220 + rand(80),
    points_received: 0
  )
end

# Some votes cast (voting in progress)
[
  { voter: diana, votes: { alice => 4, bob => 5, charlie => 2, evan => 1 } },
  { voter: bob, votes: { diana => 3, alice => 4, charlie => 3, evan => 2 } }
].each do |vote_data|
  vote_data[:votes].each do |submitter, points|
    submission = rock3_subs.find { |s| s.user == submitter }
    Vote.create!(user: vote_data[:voter], submission: submission, points: points)
    submission.increment!(:points_received, points)
  end
end

puts "Created Rock Classics with 2 COMPLETED rounds and 1 VOTING round"

# ============================================
# League 5: "Almost Done" - one vote away from auto-finalize
# ============================================
puts "\nCreating Almost Done League..."

almost_league = League.create!(
  name: "Almost Done",
  description: "Test league for auto-finalize - one vote away from completion!",
  creator: alice,
  public: false,
  points_per_voter: 10,
  bonus_for_winner: 3
)

Membership.create!(user: alice, league: almost_league, role: :admin, total_points: 0)
Membership.create!(user: bob, league: almost_league, role: :member, total_points: 0)
Membership.create!(user: charlie, league: almost_league, role: :member, total_points: 0)

# Round where 2 of 3 people have submitted votes - waiting on charlie
almost_round = Round.create!(
  league: almost_league,
  round_number: 1,
  theme: "Final Vote Test",
  description: "Log in as charlie and submit your votes to trigger auto-finalize and playlist creation",
  status: :voting,
  submission_deadline: 3.days.ago,
  voting_deadline: 3.days.from_now
)

almost_submissions = [
  { user: alice, youtube_video_id: "dQw4w9WgXcQ", song_title: "Never Gonna Give You Up", artist_name: "Rick Astley" },
  { user: bob, youtube_video_id: "9bZkp7q19f0", song_title: "Gangnam Style", artist_name: "PSY" },
  { user: charlie, youtube_video_id: "kJQP7kiw5Fk", song_title: "Despacito", artist_name: "Luis Fonsi" }
]

almost_subs = almost_submissions.map do |data|
  Submission.create!(
    round: almost_round,
    user: data[:user],
    youtube_video_id: data[:youtube_video_id],
    song_title: data[:song_title],
    artist_name: data[:artist_name],
    thumbnail_url: "https://i.ytimg.com/vi/#{data[:youtube_video_id]}/hqdefault.jpg",
    duration_seconds: 200 + rand(100),
    points_received: 0
  )
end

# Alice and Bob have voted and submitted their votes
[
  { voter: alice, votes: { bob => 5, charlie => 5 } },
  { voter: bob, votes: { alice => 6, charlie => 4 } }
].each do |vote_data|
  vote_data[:votes].each do |submitter, points|
    submission = almost_subs.find { |s| s.user == submitter }
    Vote.create!(user: vote_data[:voter], submission: submission, points: points)
    submission.increment!(:points_received, points)
  end
end

# Alice and Bob have completed voting
VotingCompletion.create!(user: alice, round: almost_round, completed_at: 1.hour.ago)
VotingCompletion.create!(user: bob, round: almost_round, completed_at: 30.minutes.ago)

puts "Created Almost Done with 1 round - waiting on CHARLIE to vote and trigger auto-finalize!"

# ============================================
# League 6: "Ready for Voting" - submissions complete, ready to start voting
# ============================================
puts "\nCreating Ready for Voting League..."

ready_league = League.create!(
  name: "Ready for Voting",
  description: "Test league for playlist creation - change status to voting to create playlist!",
  creator: diana,
  public: false,
  points_per_voter: 10,
  bonus_for_winner: 3
)

Membership.create!(user: diana, league: ready_league, role: :admin, total_points: 0)
Membership.create!(user: alice, league: ready_league, role: :member, total_points: 0)
Membership.create!(user: bob, league: ready_league, role: :member, total_points: 0)

# Round in submission phase with all submissions in - ready to move to voting
ready_round = Round.create!(
  league: ready_league,
  round_number: 1,
  theme: "Playlist Creation Test",
  description: "All submissions are in! Log in as diana (admin) and change status to 'voting' to trigger playlist creation.",
  status: :submission,
  submission_deadline: 1.day.from_now,
  voting_deadline: 5.days.from_now
)

[
  { user: diana, youtube_video_id: "fJ9rUzIMcZQ", song_title: "Bohemian Rhapsody", artist_name: "Queen" },
  { user: alice, youtube_video_id: "hTWKbfoikeg", song_title: "Smells Like Teen Spirit", artist_name: "Nirvana" },
  { user: bob, youtube_video_id: "btPJPFnesV4", song_title: "Eye of the Tiger", artist_name: "Survivor" }
].each do |data|
  Submission.create!(
    round: ready_round,
    user: data[:user],
    youtube_video_id: data[:youtube_video_id],
    song_title: data[:song_title],
    artist_name: data[:artist_name],
    thumbnail_url: "https://i.ytimg.com/vi/#{data[:youtube_video_id]}/hqdefault.jpg",
    duration_seconds: 200 + rand(100),
    points_received: 0
  )
end

puts "Created Ready for Voting with 1 round in SUBMISSION phase - change to VOTING to create playlist!"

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
end

# Site admins — runs on every seed (including production deploys), after the
# guard above, so it promotes accounts whether or not seed data was created.
site_admin_emails = [ "rwallace@gmail.com" ]
site_admin_emails << "alice@example.com" if Rails.env.development?
promoted = User.where(email: site_admin_emails).update_all(site_admin: true)
puts "Site admins ensured (#{promoted} account(s) flagged)"
