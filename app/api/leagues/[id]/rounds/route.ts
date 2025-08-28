
import { prisma } from "@/lib/db";

export async function POST(req: Request, { params }: { params: { id: string } }) {
  const body = await req.json().catch(() => ({}));
  const { theme, submitOpens, submitCloses, voteOpens, voteCloses } = body || {};
  if (!theme) return new Response(JSON.stringify({ error: "theme required" }), { status: 400 });
  const round = await prisma.round.create({
    data: {
      leagueId: params.id,
      theme,
      submitOpens: new Date(submitOpens || Date.now()),
      submitCloses: new Date(submitCloses || Date.now() + 60*60000),
      voteOpens:   new Date(voteOpens   || Date.now() + 60*60000),
      voteCloses:  new Date(voteCloses  || Date.now() + 120*60000),
    }
  });
  return new Response(JSON.stringify(round), { headers: { "content-type": "application/json" } });
}
