export async function GET(req: Request) {
  const { searchParams } = new URL(req.url);
  const query = searchParams.get("q");
  
  if (!query) {
    return new Response(JSON.stringify({ error: "Query parameter 'q' is required" }), { status: 400 });
  }

  const apiKey = process.env.YOUTUBE_API_KEY;
  if (!apiKey) {
    return new Response(JSON.stringify({ error: "YouTube API key not configured" }), { status: 500 });
  }

  try {
    const apiUrl = `https://www.googleapis.com/youtube/v3/search?part=snippet&type=video&maxResults=10&q=${encodeURIComponent(query)}&key=${apiKey}`;
    
    const response = await fetch(apiUrl);
    if (!response.ok) {
      throw new Error(`YouTube API error: ${response.status}`);
    }

    const data = await response.json();
    
    const results = data.items?.map((item: any) => ({
      id: item.id.videoId,
      title: item.snippet.title,
      artist: item.snippet.channelTitle,
      thumbnail: item.snippet.thumbnails?.default?.url,
      url: `https://www.youtube.com/watch?v=${item.id.videoId}`,
      provider: "YOUTUBE" as const
    })) || [];

    return new Response(JSON.stringify({ results }), { 
      headers: { "content-type": "application/json" } 
    });
  } catch (error) {
    console.error("YouTube search error:", error);
    return new Response(JSON.stringify({ error: "Failed to search YouTube" }), { status: 500 });
  }
}