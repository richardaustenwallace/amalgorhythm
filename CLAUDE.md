# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Amalgorhythm is a Music League clone that uses YouTube instead of Spotify. Users form leagues, compete by submitting songs matching themed rounds, and vote on each other's submissions. Submissions are anonymous until voting ends.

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

### Services
- **YoutubeService** (`app/services/youtube_service.rb`) - Handles YouTube Data API v3 calls for search and video details. Parses ISO 8601 duration format.

### Frontend
- **Hotwire/Turbo** for reactive updates without full page reloads
- **Stimulus controllers** in `app/javascript/controllers/`
  - `song_select_controller.js` - Handles song selection and form population for submissions
- **Tailwind CSS v4** - Custom component classes defined in `app/assets/tailwind/application.css`

### Routes Structure
- `/leagues` - CRUD + join/leave via member routes
- `/leagues/:league_id/rounds` - nested under leagues for creation
- `/rounds/:id` - standalone show with inline search via `search` member action
- `/submissions` - create/destroy only
- `/join/:invite_code` - join league via code

## Key Business Rules

- One submission per user per round (enforced by unique index)
- Users cannot vote for their own submission (model validation)
- Submissions are anonymous until round status becomes "completed"
- Only league admins can create rounds
- Must be league member to view rounds
