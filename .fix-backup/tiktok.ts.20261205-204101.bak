export function safeTikTokUrl(input:string){try{const u=new URL(input);return /(^|\\.)tiktok\\.com$/i.test(u.hostname)?u.toString():null}catch{return null}}
export function extractTikTokVideoId(input:string){try{const u=new URL(input);if(!/(^|\\.)tiktok\\.com$/i.test(u.hostname))return null;return u.pathname.match(/\\/video\\/(\\d+)/)?.[1]??null}catch{return null}}
export function tiktokPlayerUrl(input:string){const id=extractTikTokVideoId(input);return id?`https://www.tiktok.com/player/v1/${id}`:null}
