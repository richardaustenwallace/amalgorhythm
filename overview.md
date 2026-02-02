Project: Amalgorhythm - A Music League Clone with YouTube Music
Overview
Build a Rails application that replicates the core functionality of Music League (musicleague.com), but using YouTube Music instead of Spotify. The app lets friend groups compete by submitting songs that match themed rounds, then voting on each other's submissions.
Tech Stack

Rails 7+ with Hotwire/Turbo for reactive UI
PostgreSQL database
Redis for Sidekiq and Action Cable
Tailwind CSS for styling
Devise for authentication
YouTube Data API for song search and metadata
Docker for local development and deployment

Docker Setup
Directory Structure for Docker Files
amalgorhythm/
├── Dockerfile
├── docker-compose.yml
├── docker-compose.prod.yml
├── .dockerignore
├── bin/
│   └── docker-entrypoint
└── config/
    └── database.yml (configured for Docker)
Dockerfile (multi-stage build for production)
dockerfile# syntax=1.5.0
ARG RUBY_VERSION=3.3.0

# Base stage for gems
FROM ruby:$RUBY_VERSION-slim AS base

WORKDIR /rails

# Set production environment
ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="development:test"

# Build stage
FROM base AS build

# Install packages needed to build gems
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    build-essential \
    git \
    libpq-dev \
    libvips \
    node-gyp \
    pkg-config \
    curl

# Install Node.js and Yarn
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
    apt-get install -y nodejs && \
    npm install -g yarn

# Install gems
COPY Gemfile Gemfile.lock ./
RUN bundle install && \
    rm -rf ~/.bundle/ "${BUNDLE_PATH}"/ruby/*/cache "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git

# Install node modules
COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile

# Copy application code
COPY . .

# Precompile bootsnap code for faster boot times
RUN bundle exec bootsnap precompile app/ lib/

# Precompile assets
RUN SECRET_KEY_BASE_DUMMY=1 ./bin/rails assets:precompile

# Final stage for production
FROM base

# Install packages needed for deployment
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    curl \
    libpq-dev \
    libvips \
    postgresql-client && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Copy built artifacts
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY --from=build /rails /rails

# Run and own only the runtime files as a non-root user
RUN useradd rails --create-home --shell /bin/bash && \
    chown -R rails:rails db log storage tmp
USER rails:rails

# Entrypoint prepares the database
ENTRYPOINT ["/rails/bin/docker-entrypoint"]

EXPOSE 3000
CMD ["./bin/rails", "server", "-b", "0.0.0.0"]
docker-compose.yml (local development)
yamlservices:
  web:
    build:
      context: .
      dockerfile: Dockerfile.dev
    command: bash -c "rm -f tmp/pids/server.pid && bin/rails server -b 0.0.0.0"
    volumes:
      - .:/rails
      - bundle:/usr/local/bundle
      - node_modules:/rails/node_modules
    ports:
      - "3000:3000"
    depends_on:
      - db
      - redis
    environment:
      - DATABASE_URL=postgres://postgres:password@db:5432/amalgorhythm_development
      - REDIS_URL=redis://redis:6379/0
      - YOUTUBE_API_KEY=${YOUTUBE_API_KEY}
    tty: true
    stdin_open: true

  db:
    image: postgres:16
    volumes:
      - postgres:/var/lib/postgresql/data
    environment:
      - POSTGRES_PASSWORD=password
      - POSTGRES_DB=amalgorhythm_development
    ports:
      - "5432:5432"

  redis:
    image: redis:7-alpine
    volumes:
      - redis:/data
    ports:
      - "6379:6379"

  sidekiq:
    build:
      context: .
      dockerfile: Dockerfile.dev
    command: bundle exec sidekiq
    volumes:
      - .:/rails
      - bundle:/usr/local/bundle
    depends_on:
      - db
      - redis
    environment:
      - DATABASE_URL=postgres://postgres:password@db:5432/amalgorhythm_development
      - REDIS_URL=redis://redis:6379/0
      - YOUTUBE_API_KEY=${YOUTUBE_API_KEY}

volumes:
  postgres:
  redis:
  bundle:
  node_modules:
Dockerfile.dev (development - no multi-stage, includes dev dependencies)
dockerfileFROM ruby:3.3.0-slim

WORKDIR /rails

# Install dependencies
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    build-essential \
    git \
    libpq-dev \
    libvips \
    curl \
    postgresql-client

# Install Node.js and Yarn
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
    apt-get install -y nodejs && \
    npm install -g yarn

# Set development environment
ENV RAILS_ENV=development

# Install gems
COPY Gemfile Gemfile.lock ./
RUN bundle install

# Install node modules
COPY package.json yarn.lock ./
RUN yarn install

COPY . .

EXPOSE 3000

CMD ["./bin/rails", "server", "-b", "0.0.0.0"]
bin/docker-entrypoint
bash#!/bin/bash -e

# If running the rails server then create or migrate existing database
if [ "${1}" == "./bin/rails" ] && [ "${2}" == "server" ]; then
  ./bin/rails db:prepare
fi

exec "${@}"
```

Make it executable: `chmod +x bin/docker-entrypoint`

#### .dockerignore
```
.git
.gitignore
.dockerignore
.env*
!.env.example
log/*
tmp/*
storage/*
public/assets
public/packs
node_modules
coverage/
.rspec
.rubocop*
README.md
docker-compose*.yml
Dockerfile*
config/database.yml (Docker-compatible)
yamldefault: &default
  adapter: postgresql
  encoding: unicode
  pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
  url: <%= ENV["DATABASE_URL"] %>

development:
  <<: *default
  database: amalgorhythm_development

test:
  <<: *default
  database: amalgorhythm_test

production:
  <<: *default
Local Development Commands
bash# Build and start everything
docker compose up --build

# Run in background
docker compose up -d

# View logs
docker compose logs -f web

# Run Rails commands
docker compose exec web bin/rails db:migrate
docker compose exec web bin/rails console
docker compose exec web bin/rails generate model User

# Run tests
docker compose exec web bin/rails test

# Stop everything
docker compose down

# Stop and remove volumes (fresh start)
docker compose down -v
```

#### Environment Variables

Create a `.env` file for local development:
```
YOUTUBE_API_KEY=your_youtube_api_key_here
```

Create a `.env.example` for the repo:
```
YOUTUBE_API_KEY=
Deployment Configuration
Render (render.yaml)
yamlservices:
  - type: web
    name: amalgorhythm
    env: docker
    dockerfilePath: ./Dockerfile
    envVars:
      - key: DATABASE_URL
        fromDatabase:
          name: amalgorhythm-db
          property: connectionString
      - key: REDIS_URL
        fromService:
          name: amalgorhythm-redis
          type: redis
          property: connectionString
      - key: RAILS_MASTER_KEY
        sync: false
      - key: YOUTUBE_API_KEY
        sync: false

  - type: worker
    name: amalgorhythm-sidekiq
    env: docker
    dockerfilePath: ./Dockerfile
    dockerCommand: bundle exec sidekiq
    envVars:
      - key: DATABASE_URL
        fromDatabase:
          name: amalgorhythm-db
          property: connectionString
      - key: REDIS_URL
        fromService:
          name: amalgorhythm-redis
          type: redis
          property: connectionString
      - key: RAILS_MASTER_KEY
        sync: false
      - key: YOUTUBE_API_KEY
        sync: false

  - type: redis
    name: amalgorhythm-redis
    plan: free

databases:
  - name: amalgorhythm-db
    plan: free
Fly.io (fly.toml)
tomlapp = "amalgorhythm"
primary_region = "ord"

[build]

[env]
  RAILS_ENV = "production"
  RAILS_LOG_TO_STDOUT = "true"
  RAILS_SERVE_STATIC_FILES = "true"

[http_service]
  internal_port = 3000
  force_https = true
  auto_stop_machines = true
  auto_start_machines = true
  min_machines_running = 0
  processes = ["app"]

[[vm]]
  cpu_kind = "shared"
  cpus = 1
  memory_mb = 512

[processes]
  app = "./bin/rails server -b 0.0.0.0"
  sidekiq = "bundle exec sidekiq"
Fly.io deployment commands:
bash# Initial setup
fly launch

# Create Postgres
fly postgres create --name amalgorhythm-db
fly postgres attach amalgorhythm-db

# Create Redis
fly redis create --name amalgorhythm-redis

# Set secrets
fly secrets set RAILS_MASTER_KEY=$(cat config/master.key)
fly secrets set YOUTUBE_API_KEY=your_key_here

# Deploy
fly deploy
```

---

### Core Functionality

#### Authentication & Users
- Users sign up with email/password (Devise)
- User profile includes display name and optional avatar
- Future: OAuth with Google/YouTube

#### Leagues
- Any user can create a league
- Creator becomes the admin
- Leagues have a name, description, and configurable number of rounds
- Leagues can be public (joinable by anyone) or private (invite code required)
- Generate shareable invite links/codes for private leagues
- Admin can remove members and manage settings

#### Rounds
- Admin creates rounds with a theme and description (e.g., "Guilty Pleasures - A song you secretly love but wouldn't admit")
- Each round has two phases with deadlines:
  1. **Submission phase**: Members submit one song each
  2. **Voting phase**: Members vote on all submissions (can't vote for own song)
- Admin sets deadlines for each phase
- Rounds progress automatically when deadlines pass (use background jobs)

#### Submissions
- During submission phase, members search for songs via YouTube
- Each member submits exactly one song per round
- Submissions are **anonymous** during voting—other members don't see who submitted what
- Submitter can add an optional comment explaining their pick
- After voting ends, submitters are revealed

#### Voting System
- Members assign points to their favorite submissions
- Music League style: You get a set number of points to distribute (e.g., 10 points)
- You can give all points to one song or spread them across several
- Cannot vote for your own submission
- Votes are hidden until voting phase ends

#### Scoring & Leaderboard
- Points from votes accumulate on the leaderboard
- Track per-round winners and overall league standings
- Bonus points for winning a round (configurable)
- Display running leaderboard within each league

#### YouTube Integration
- Search YouTube Music catalog when submitting
- Store: YouTube video ID, title, artist/channel, thumbnail URL, duration
- Embed YouTube player for listening during voting
- Pull metadata from YouTube Data API

#### Notifications (can be phase 2)
- Email notifications for:
  - Invited to a league
  - New round started
  - Submission deadline approaching
  - Voting phase started
  - Round results revealed

### Data Model
```
User
- email, password (Devise fields)
- display_name
- avatar_url (optional)
- timestamps

League
- name
- description
- invite_code (unique, for private leagues)
- public (boolean, default false)
- rounds_count (how many rounds planned)
- points_per_voter (default 10)
- bonus_for_winner (default 3)
- creator_id (foreign key to User)
- timestamps

Membership
- user_id
- league_id
- role (enum: member, admin)
- total_points (cached leaderboard score)
- timestamps
- unique index on [user_id, league_id]

Round
- league_id
- round_number
- theme
- description
- status (enum: pending, submission, voting, completed)
- submission_deadline (datetime)
- voting_deadline (datetime)
- timestamps

Submission
- round_id
- user_id
- youtube_video_id
- song_title
- artist_name
- thumbnail_url
- duration_seconds
- submitter_comment (optional)
- points_received (cached vote total)
- timestamps
- unique index on [round_id, user_id]

Vote
- submission_id
- user_id (the voter)
- points (integer, how many points assigned)
- timestamps
- unique index on [submission_id, user_id]

Comment (optional, for discussion during voting)
- submission_id
- user_id
- body
- timestamps
Key Business Rules

Users can only be in a league once (one membership per user per league)
Users can only submit once per round
Users cannot vote for their own submission
Total points a user assigns in a round must equal the league's points_per_voter setting
Submissions are anonymous until round status becomes "completed"
Only league admins can create rounds and manage settings
Users can only vote during the voting phase
Users can only submit during the submission phase

Pages/Views Needed

Home/Dashboard: List of user's leagues, pending actions (need to submit, need to vote)
League Index: Browse public leagues / enter invite code
League Show: Current round, leaderboard, past rounds, members
Round Show: During submission phase: search and submit. During voting: playlist with voting UI. After completion: results with reveals
New League Form: Create a league
New Round Form: Admin creates a round with theme and deadlines
User Profile: Basic profile, leagues joined, stats

UI/UX Notes

Use Turbo Frames for reactive updates (submitting, voting) without full page reloads
Voting should feel smooth—update point totals live as user adjusts
YouTube embeds should allow preview listening without leaving the page
Mobile-friendly design
Visual countdown timers for deadlines

Getting Started
bash# Create the Rails app (outside Docker first, then Dockerize)
rails new amalgorhythm --css=tailwind --database=postgresql --skip-docker

# Or start fresh in Docker:
# 1. Create a minimal directory with Gemfile containing only rails gem
# 2. Run: docker compose run --rm web rails new . --force --css=tailwind --database=postgresql --skip-docker

# After app is created:
docker compose up --build
docker compose exec web bin/rails db:create
docker compose exec web bin/rails db:migrate
YouTube API Notes

Use YouTube Data API v3
Endpoint for search: GET https://www.googleapis.com/youtube/v3/search
Need API key from Google Cloud Console
Search with type=video and videoCategoryId=10 (Music category)
Rate limits apply—cache search results where possible

