
# Amalgorhythm — Music League MVP (YouTube + Apple Music)

A working prototype of a Music League-style game using **YouTube** + **Apple Music** embeds (no Spotify lock-in).

## Features (MVP)
- Create a **league** + **round**
- Submit tracks via **YouTube** or **Apple Music** URLs
- Listen with embeddable players
- Vote (max **3** per user per round)
- Results tally

## Quick Start (Docker Compose)
```bash
cp .env.example .env
docker compose up -d --build
# Initialize DB schema
docker compose exec web npx prisma migrate dev --name init
open http://localhost:3000
```

### Local Dev (no Docker)
```bash
npm install
cp .env.example .env
npx prisma migrate dev --name init
npm run dev
# open http://localhost:3000
```

## K8s Dev (kind/minikube)
```bash
# Build & push image first (or use local registry mirroring)
docker build -t YOUR_DOCKER_USER/amalgorhythm:latest .
docker push YOUR_DOCKER_USER/amalgorhythm:latest

kubectl apply -f k8s/postgres-statefulset.yaml
kubectl apply -f k8s/configmap.yaml -f k8s/deployment.yaml -f k8s/service.yaml -f k8s/ingress.yaml

# Add `amalgorhythm.local` to /etc/hosts pointing to ingress
```
