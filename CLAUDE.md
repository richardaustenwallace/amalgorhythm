# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Amalgorhythm is a Music League clone that uses YouTube instead of Spotify. Users form leagues, compete by submitting songs matching themed rounds, and vote on each other's submissions. Submissions are anonymous until voting ends.

A companion Hotwire Native iOS shell lives in the sibling repo `../amalgorhythm-ios` (scaffold only: DEBUG builds point at localhost:3000, Release at amalgorhythm.studio).

## Development Environment

This project runs in Docker. All Rails commands should be run inside the container:

```bash
# Start services
docker compose up

# Rebuild after Gemfile/Dockerfile changes
docker compose up --build

# Rails commands
docker compose exec web bin/rails console
docker compose exec web bin/rails db:migrate
docker compose exec web bin/rails db:seed

# Run tests
docker compose exec web bin/rails test

# Stop and clean volumes for fresh start
docker compose down -v
```

Note: Uses Ruby 3.2.2 (not 3.3) due to gem compatibility issues with connection_pool.

Seed data creates users alice@example.com … evan@example.com (password `password123`) in a "Test League".

## Production

- Live at **amalgorhythm.studio** on Render's free tier, managed by `render.yaml` (blueprint).
- `main` is the working branch. Deploys happen from the `production` branch; ship with `git push origin main:production`.
- **Postgres is a free Render instance created 2026-07-04 and will be DELETED ~Aug 3 2026** (free DBs last 30 days + 14 grace, no backups). Rotate or upgrade before then.
- Render start command runs `db:migrate` AND `db:seed` on every deploy — remove `db:seed` once real users exist.
- ActionCable uses the async adapter (fine for the single Puma process). A former external Redis died; `ACTION_CABLE_ADAPTER`/`REDIS_URL` env vars were removed from Render. `cable.yml` still supports Redis if re-added.
- ActiveStorage uses `:local` (ephemeral disk) in production — uploaded avatars vanish on restart, accepted for now. `config/storage.yml` has a commented Cloudflare R2 block with activation steps.

## Environment Variables

Create `.env` in project root with:
```
YOUTUBE_API_KEY=your_key_here
```

## Architecture

### Core Domain Flow
1. Users create/join Leagues via invite codes
2. Admins create Rounds with themes and deadlines
3. During submission phase: members search YouTube, select a song, submit
4. During voting phase: members distribute points to other submissions (can't vote for own)
5. After voting: submitters revealed, points tallied, leaderboard updated

### Key Models
- **League** - Auto-generates `invite_code`, has `points_per_voter` setting
- **Membership** - Junction between User/League with `role` enum (member/admin)
- **Round** - `status` enum: pending → submission → voting → completed
- **Submission** - Unique per round/user, stores YouTube video metadata
- **Vote** - Validates user cannot vote for their own submission
- **Message** - Polymorphic chat message (League or Round `messageable`)
- **User** - `display_name` is the username (case-insensitive unique via LOWER() index); `has_one_attached :avatar` with a 96×96 `:thumb` variant, 2 MB / image-type validations

### Services
- **YoutubeService** (`app/services/youtube_service.rb`) - Handles YouTube Data API v3 calls for search and video details. Parses ISO 8601 duration format.

### Frontend
- **Hotwire/Turbo** for reactive updates without full page reloads
- **Stimulus controllers** in `app/javascript/controllers/`
  - `song_select_controller.js` - Handles song selection and form population for submissions
- **Tailwind CSS v4** with semantic design tokens defined in `app/assets/tailwind/application.css`:
  - Surfaces `bg-canvas` / `bg-surface` / `bg-surface-2`, text `text-ink` / `text-soft` / `text-faint`, borders `border-edge`, plus `accent`, `success`, `warn`, `danger` and their `*-soft` variants
  - **NEVER use raw `gray-*`/`indigo-*` utilities or `dark:` variants** — the tokens handle dark mode automatically
  - Fonts: Bricolage Grotesque (`font-display`), Instrument Sans (body), Space Mono (`font-mono` — used for all numbers, codes, and scores)
- **Avatars**: render with `<%= render "shared/avatar", user:, size: :xs|:sm|:md %>` — shows the uploaded image or a deterministic colored-initials fallback

### Chat
- League chat lives at `/leagues/:id/chat`; messages POST to nested `/leagues/:league_id/messages` and broadcast over raw ActionCable (`chat_league_<id>` / `chat_round_<id>` channels)
- The message partial is viewer-neutral; "my message" styling is applied client-side by `chat_controller.js` via `data-user-id`, and appends dedupe by `data-message-id`
- `MessagesController#render_message` renders via `ApplicationController.renderer` configured with the request host — without it, avatar URLs point at example.org

### Routes Structure
- `/leagues` - CRUD + join/leave/chat/members via member routes
- `/leagues/:league_id/rounds` - nested under leagues for creation
- `/leagues/:league_id/messages` - league chat message create
- `/rounds/:id` - standalone show with inline search via `search` member action
- `/submissions` - create/destroy only
- `/join/:invite_code` - join league via code

## Key Business Rules

- One submission per user per round (enforced by unique index)
- Users cannot vote for their own submission (model validation)
- Submissions are anonymous until round status becomes "completed"
- Only league admins can create rounds
- Must be league member to view rounds
- Members page (`/leagues/:id/members`) is admin-only (promote/demote/remove)

## Known Gaps / Next Up

- Tests are all stubs (0% coverage) — biggest debt
- `app/views/messages/_chat_box.html.erb` is a working round-chat partial rendered nowhere; route + channel support exist. Wire it into `rounds/show`
- Round lifecycle transitions are manual — no deadline enforcement or email
- Persistent avatar storage in production needs the Cloudflare R2 block in `config/storage.yml` activated
