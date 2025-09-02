export async function GET(req: Request) {
  const { searchParams } = new URL(req.url);
  const query = searchParams.get("q");
  
  if (!query) {
    return new Response(JSON.stringify({ error: "Query parameter 'q' is required" }), { status: 400 });
  }

  const developerToken = process.env.APPLE_MUSIC_DEVELOPER_TOKEN;
  if (!developerToken) {
    return new Response(JSON.stringify({ error: "Apple Music developer token not configured" }), { status: 500 });
  }

  try {
    const apiUrl = `https://api.music.apple.com/v1/catalog/us/search?term=${encodeURIComponent(query)}&types=songs&limit=10`;
    
    const response = await fetch(apiUrl, {
      headers: {
        'Authorization': `Bearer ${developerToken}`,
        'Music-User-Token': '', // Optional: for user-specific results
      }
    });

    if (!response.ok) {
      throw new Error(`Apple Music API error: ${response.status}`);
    }

    const data = await response.json();
    
    const results = data.results?.songs?.data?.map((item: any) => ({
      id: item.id,
      title: item.attributes.name,
      artist: item.attributes.artistName,
      thumbnail: item.attributes.artwork?.url?.replace('{w}', '100').replace('{h}', '100'),
      url: item.attributes.url,
      provider: "APPLE_MUSIC" as const
    })) || [];

    return new Response(JSON.stringify({ results }), { 
      headers: { "content-type": "application/json" } 
    });
  } catch (error) {
    console.error("Apple Music search error:", error);
    return new Response(JSON.stringify({ error: "Failed to search Apple Music" }), { status: 500 });
  }
}