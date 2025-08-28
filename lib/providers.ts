
export type Provider = "YOUTUBE" | "APPLE_MUSIC";

export function parseTrackUrl(rawUrl: string): { provider: Provider; providerId: string } | null {
  let url: URL;
  try { url = new URL(rawUrl); } catch { return null; }
  const host = url.hostname.toLowerCase();

  // YouTube
  if (host.includes("youtube.com") || host === "youtu.be") {
    let id = url.searchParams.get("v");
    if (!id && host === "youtu.be") id = url.pathname.slice(1);
    if (!id && url.pathname.startsWith("/shorts/")) id = url.pathname.split("/")[2];
    if (id) return { provider: "YOUTUBE", providerId: id };
  }

  // Apple Music song
  if (host.endsWith("music.apple.com")) {
    const parts = url.pathname.split("/").filter(Boolean);
    const idx = parts.indexOf("song");
    if (idx >= 0) {
      const providerId = parts[parts.length - 1];
      if (providerId) return { provider: "APPLE_MUSIC", providerId };
    }
  }
  return null;
}

export async function fetchYouTubeOEmbed(pageUrl: string): Promise<{ title: string; thumbnailUrl?: string } | null> {
  try {
    const oembed = `https://www.youtube.com/oembed?url=${encodeURIComponent(pageUrl)}&format=json`;
    const res = await fetch(oembed, { cache: "no-store" });
    if (!res.ok) return null;
    const json = await res.json();
    return { title: json.title, thumbnailUrl: json.thumbnail_url };
  } catch { return null; }
}
