
import Player from "@/app/components/Player";
import SubmissionForm from "./SubmissionForm";
import VoteForm from "./VoteForm";
import Results from "./Results";

async function getRound(id: string) {
  const base = process.env.NEXT_PUBLIC_APP_URL || "http://localhost:3000";
  const r = await fetch(`${base}/api/rounds/${id}`, { cache: "no-store" });
  if (!r.ok) return null;
  return r.json();
}

export default async function RoundPage({ params }: { params: { id: string } }) {
  const data = await getRound(params.id);
  if (!data) return <main><p>Round not found.</p></main>;
  const { round, submissions, windows } = data;
  return (
    <main>
      <div className="card">
        <h2>{round.theme}</h2>
        <p><b>ID:</b> <code>{round.id}</code></p>
        <p>Submit: {new Date(windows.submitOpens).toLocaleString()} → {new Date(windows.submitCloses).toLocaleString()} · Vote: {new Date(windows.voteOpens).toLocaleString()} → {new Date(windows.voteCloses).toLocaleString()}</p>
      </div>

      <div className="card">
        <h3>Submit</h3>
        <SubmissionForm roundId={round.id} />
      </div>

      <div className="card">
        <h3>Listen</h3>
        {submissions.length === 0 ? <p>No submissions yet.</p> : submissions.map((s: any) => (
          <div key={s.id} style={{ marginBottom: 12 }}>
            <div><b>{s.title}</b></div>
            <Player provider={s.provider} providerId={s.providerId} />
          </div>
        ))}
      </div>

      <div className="card">
        <h3>Vote</h3>
        <VoteForm roundId={round.id} submissions={submissions} />
      </div>

      <div className="card">
        <h3>Results</h3>
        <Results roundId={round.id} />
      </div>
    </main>
  );
}

