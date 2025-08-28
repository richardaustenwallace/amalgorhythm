
import { prisma } from "@/lib/db";

export async function GET(_: Request, { params }: { params: { id: string } }) {
  const roundId = params.id;
  const data = await prisma.submission.findMany({
    where: { roundId },
    include: { votes: true },
  });
  const results = data
    .map((s) => ({ id: s.id, title: s.title, url: s.url, points: s.votes.length }))
    .sort((a, b) => b.points - a.points);
  return new Response(JSON.stringify({ results }), { headers: { "content-type": "application/json" } });
}
