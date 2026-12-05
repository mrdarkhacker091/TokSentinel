/** Validate TikTok URLs before using them in embeds or report metadata. */
export function safeTikTokUrl(input: string): string | null {
  try {
    const url = new URL(input);
    return /(^|\.)tiktok\.com$/i.test(url.hostname)
      ? url.toString()
      : null;
  } catch {
    return null;
  }
}

/** Extract the numeric video ID from a standard TikTok video URL. */
export function extractTikTokVideoId(input: string): string | null {
  try {
    const url = new URL(input);
    if (!/(^|\.)tiktok\.com$/i.test(url.hostname)) return null;
    return url.pathname.match(/\/video\/(\d+)/)?.[1] ?? null;
  } catch {
    return null;
  }
}

export function tiktokPlayerUrl(input: string): string | null {
  const id = extractTikTokVideoId(input);
  return id ? `https://www.tiktok.com/player/v1/${id}` : null;
}
