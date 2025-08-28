
import { prisma } from "@/lib/db";

export async function POST(req: Request, { params }: { params: { id: string } }) {
  const roundId = params.id;
  const body = await req.json().catch(() => ({}));
  const { nickname, submissionId } = body || {};
  if (!nickname || !submissionId) return new Response(JSON.stringify({ error: "nickname and submissionId required" }), { status: 400 });

  const round = await prisma.round.findUnique({ where: { id: roundId } });
  if (!round) return new Response(JSON.stringify({ error: "round not found" }), { status: 404 });

  const now = new Date();
  if (now < round.voteOpens || now > round.voteCloses) {
    return new Response(JSON.stringify({ error: "voting window closed" }), { status: 403 });
  }

  const user = await prisma.user.upsert({ where: { nickname }, update: {}, create: { nickname } });

  const votesSoFar = await prisma.vote.count({ where: { userId: user.id, roundId } });
  if (votesSoFar >= 3) {
    return new Response(JSON.stringify({ error: "max 3 votes reached" }), { status: 403 });
  }

  try {
    const vote = await prisma.vote.create({ data: { userId: user.id, roundId, submissionId } });
    return new Response(JSON.stringify(vote), { headers: { "content-type": "application/json" } });
  } catch (e) {
    return new Response(JSON.stringify({ error: "could not vote (duplicate?)" }), { status: 400 });
  }
}
