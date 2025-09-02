# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Common Development Commands

### Development
- `npm run dev` - Start development server on port 3000
- `npm run build` - Build production version (includes Prisma generate)
- `npm run start` - Start production server on $PORT (defaults to 3000)
- `npm run lint` - Run ESLint

### Database Management
- `npx prisma migrate dev --name <name>` - Create and apply new migration
- `npx prisma generate` - Generate Prisma client after schema changes
- `npx prisma studio` - Open Prisma Studio to view/edit database

### Docker Development
- `docker compose up -d --build` - Start app with PostgreSQL
- `docker compose exec web npx prisma migrate dev --name init` - Initialize DB in Docker

## Architecture Overview

This is a Music League MVP built with Next.js 14 (App Router) that supports both YouTube and Apple Music instead of Spotify.

### Core Structure
- **Next.js 14 with App Router**: Uses the new `app/` directory structure
- **Database**: PostgreSQL with Prisma ORM
- **Deployment**: Docker + Kubernetes manifests included

### Key Models (Prisma Schema)
- `User` - Players identified by unique nickname
- `League` - Game containers with invite codes
- `Round` - Time-bounded submission/voting periods within leagues
- `Submission` - Music tracks from YouTube or Apple Music
- `Vote` - User votes on submissions (max 3 per user per round)

### API Routes Structure
- `app/api/health/` - Health check endpoint
- `app/api/leagues/` - League management (create, join)
- `app/api/leagues/[id]/rounds/` - Round management within leagues
- `app/api/rounds/[id]/` - Individual round operations
- `app/api/rounds/[id]/submit/` - Submit tracks to rounds
- `app/api/rounds/[id]/votes/` - Vote on submissions
- `app/api/rounds/[id]/results/` - View round results

### Database Connection
Database connection is handled via `lib/db.ts` with connection pooling and development-mode singleton pattern.

### Environment Variables
Copy `.env.example` to `.env` and configure:
- `DATABASE_URL` - PostgreSQL connection string
- `NEXT_PUBLIC_APP_URL` - Frontend URL for embeds/links

### Key Components
- `app/components/Player.tsx` - Music player component for YouTube/Apple Music
- `app/rounds/[id]/SubmissionForm.tsx` - Track submission interface
- `app/rounds/[id]/VoteForm.tsx` - Voting interface
- `app/rounds/[id]/Results.tsx` - Results display

## Development Notes

The app uses Prisma with PostgreSQL. After schema changes, always run `npx prisma generate` before building.

Music providers are handled via the `Provider` enum (YOUTUBE, APPLE_MUSIC) with URLs stored directly in submissions.

Voting is limited to 3 votes per user per round via the unique constraint on `Vote` model.