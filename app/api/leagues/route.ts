
import { prisma } from "@/lib/db";

function randomCode(len = 8) {
  const chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  return Array.from({ length: len }, () => chars[Math.floor(Math.random() * chars.length)]).join("");
}

export async function POST(req: Request) {
  const body = await req.json().catch(() => ({}));
  const { name, description, isPublic } = body || {};
  if (!name) return new Response(JSON.stringify({ error: "name required" }), { status: 400 });
  const league = await prisma.league.create({
    data: { name, description, isPublic: !!isPublic, inviteCode: randomCode() },
  });
  return new Response(JSON.stringify(league), { headers: { "content-type": "application/json" } });
}
