# Clear existing data in development
if Rails.env.development?
  puts "Clearing existing data..."
  Vote.destroy_all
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

# Create a sample round in submission phase
round = Round.create!(
  league: test_league,
  round_number: 1,
  theme: "Guilty Pleasures",
  description: "Submit a song you secretly love but wouldn't normally admit to!",
  status: :submission,
  submission_deadline: 3.days.from_now,
  voting_deadline: 6.days.from_now
)

puts "Created Round 1: #{round.theme}"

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
