
import { prisma } from "@/lib/db";

export async function POST(req: Request) {
  const body = await req.json().catch(() => ({}));
  const { inviteCode, nickname } = body || {};
  if (!inviteCode || !nickname) return new Response(JSON.stringify({ error: "inviteCode and nickname required" }), { status: 400 });

  const league = await prisma.league.findUnique({ where: { inviteCode } });
  if (!league) return new Response(JSON.stringify({ error: "invalid invite" }), { status: 404 });

  const user = await prisma.user.upsert({ where: { nickname }, update: {}, create: { nickname } });
  // MVP: we don't store memberships table; joining is just verifying league + creating a user
  return new Response(JSON.stringify({ ok: true, leagueId: league.id, userId: user.id }), { headers: { "content-type": "application/json" } });
}
