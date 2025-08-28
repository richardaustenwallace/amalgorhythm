
export default function Player({ provider, providerId }:{ provider: "YOUTUBE" | "APPLE_MUSIC"; providerId: string }) {
  if (provider === "YOUTUBE") {
    return (
      <div style={{ aspectRatio: "16/9", width: "100%" }}>
        <iframe
          style={{ width: "100%", height: "100%", border: 0, borderRadius: 12 }}
          src={`https://www.youtube.com/embed/${providerId}?rel=0&modestbranding=1`}
          title="YouTube"
          allow="accelerometer; autoplay; clipboard-write; encrypted-media; picture-in-picture; web-share"
          allowFullScreen
        />
      </div>
    );
  }
  return (
    <iframe
      allow="autoplay *; encrypted-media *; fullscreen *; clipboard-write"
      height={175}
      style={{ width: "100%", overflow: "hidden", borderRadius: 12, border: 0 }}
      sandbox="allow-forms allow-popups allow-same-origin allow-scripts allow-storage-access-by-user-activation allow-top-navigation-by-user-activation"
      src={`https://embed.music.apple.com/us/song/${providerId}`}
      title="Apple Music"
    />
  );
}
