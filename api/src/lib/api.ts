export async function getLyrics(artist: string, title: string) {
  const rawLyricsData = await fetch(
    `https://lrclib.net/api/search?q=${artist}+${title}`,
  );
  const cleanLyricsData = await rawLyricsData.json();
  const bestLyricsData =
    cleanLyricsData.find((candidate) => candidate.syncedLyrics) ??
    cleanLyricsData[0];
  return bestLyricsData;
}

export async function getClip(artist: string, title: string) {
  const key = process.env.YT_APIKEY;
  if (!key) throw new Error("YT_APIKEY manquante");

  const params = new URLSearchParams({
    part: "snippet",
    type: "video",
    videoEmbeddable: "true",
    maxResults: "1",
    q: `${artist} ${title}`,
    key,
  });
  const response = await fetch(
    `https://youtube.googleapis.com/youtube/v3/search?${params}`,
  );
  if (!response.ok) throw new Error(`YouTube a répondu ${response.status}`);

  const data = await response.json();
  return data.items[0]?.id.videoId ?? null;
}
