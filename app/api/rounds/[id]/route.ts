
import { prisma } from "@/lib/db";

export async function GET(_: Request, { params }: { params: { id: string } }) {
  const round = await prisma.round.findUnique({ where: { id: params.id } });
  if (!round) return new Response(JSON.stringify({ error: "round not found" }), { status: 404 });

  const submissions = await prisma.submission.findMany({ where: { roundId: params.id }, orderBy: { createdAt: "asc" } });

  return new Response(JSON.stringify({
    round,
    submissions,
    windows: {
      submitOpens: round.submitOpens.toISOString(),
      submitCloses: round.submitCloses.toISOString(),
      voteOpens:   round.voteOpens.toISOString(),
      voteCloses:  round.voteCloses.toISOString(),
    }
  }), { headers: { "content-type": "application/json" } });
}
