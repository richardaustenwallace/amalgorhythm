
import { prisma } from "@/lib/db";
import { parseTrackUrl, fetchYouTubeOEmbed } from "@/lib/providers";

export async function POST(req: Request, { params }: { params: { id: string } }) {
  const roundId = params.id;
  const body = await req.json().catch(() => ({}));
  const { nickname, url } = body || {};
  if (!nickname || !url) return new Response(JSON.stringify({ error: "nickname and url required" }), { status: 400 });

  const round = await prisma.round.findUnique({ where: { id: roundId } });
  if (!round) return new Response(JSON.stringify({ error: "round not found" }), { status: 404 });

  const now = new Date();
  if (now < round.submitOpens || now > round.submitCloses) {
    return new Response(JSON.stringify({ error: "submission window closed" }), { status: 403 });
  }

  const parsed = parseTrackUrl(url);
  if (!parsed) return new Response(JSON.stringify({ error: "Unsupported URL" }), { status: 400 });
  const { provider, providerId } = parsed;

  const user = await prisma.user.upsert({ where: { nickname }, update: {}, create: { nickname } });

  let title = url;
  let thumbnailUrl: string | undefined;
  if (provider === "YOUTUBE") {
    const meta = await fetchYouTubeOEmbed(url);
    if (meta?.title) title = meta.title;
    if (meta?.thumbnailUrl) thumbnailUrl = meta.thumbnailUrl;
  }

  const submission = await prisma.submission.create({
    data: { roundId, userId: user.id, provider, providerId, url, title, thumbnailUrl }
  });

  return new Response(JSON.stringify(submission), { headers: { "content-type": "application/json" } });
}
