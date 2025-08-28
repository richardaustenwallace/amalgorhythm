
"use client";
import { useState } from "react";

export default function SetupPage() {
  const [league, setLeague] = useState<any>(null);
  const [round, setRound] = useState<any>(null);
  const [error, setError] = useState<string | null>(null);

  async function createLeague(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setError(null);
    const f = new FormData(e.currentTarget);
    const res = await fetch("/api/leagues", {
      method: "POST",
      body: JSON.stringify({
        name: f.get("name") || "Friday Bangers",
        description: f.get("description"),
        isPublic: f.get("isPublic") === "on"
      })
    });
    const j = await res.json();
    if (!res.ok) { setError(j.error || "Failed"); return; }
    setLeague(j);
  }

  async function createRound(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setError(null);
    if (!league?.id) { setError("Create a league first"); return; }
    const f = new FormData(e.currentTarget);
    const now = new Date();
    const body = {
      theme: f.get("theme") || "Open theme",
      submitOpens: now.toISOString(),
      submitCloses: new Date(now.getTime() + 60*60000).toISOString(),
      voteOpens:   new Date(now.getTime() + 60*60000).toISOString(),
      voteCloses:  new Date(now.getTime() + 120*60000).toISOString(),
    };
    const res = await fetch(`/api/leagues/${league.id}/rounds`, { method: "POST", body: JSON.stringify(body) });
    const j = await res.json();
    if (!res.ok) { setError(j.error || "Failed"); return; }
    setRound(j);
  }

  return (
    <main>
      <div className="card">
        <h2>Create League</h2>
        <form onSubmit={createLeague}>
          <input name="name" placeholder="League name" required />
          <input name="description" placeholder="Optional description" />
          <label><input type="checkbox" name="isPublic" /> Public</label>
          <button className="btn">Create</button>
        </form>
        {league && <p>League <b>{league.name}</b> — id <code>{league.id}</code> — invite <code>{league.inviteCode}</code></p>}
      </div>

      <div className="card">
        <h2>Create Round</h2>
        <form onSubmit={createRound}>
          <input name="theme" placeholder="Round theme" />
          <button className="btn">Create Round</button>
        </form>
        {round && <p>Round <b>{round.theme}</b> — id <code>{round.id}</code> — <a className="btn" href={`/rounds/${round.id}`}>Open Round</a></p>}
        {error && <p>{error}</p>}
      </div>
    </main>
  );
}
