# TokSentinel v2.0

A Vercel-compatible Next.js + Supabase community safety-reporting application.

## Honest feature boundaries
- This app accepts private community complaints, evidence, duplicate checks, admin review, user management, audit events, account deletion requests, CAPTCHA verification and database-backed rate limiting.
- TikTok video embeds use TikTok's public embed/player facilities where available.
- TikTok Login Kit OAuth is scaffolded for approved app credentials/scopes. Tokens are encrypted at rest using `TOKEN_ENCRYPTION_KEY`.
- Data Portability API, Commercial Content API, Green Screen Kit, Research API, Content Posting API and other products are documented integration adapters. Actual use depends on TikTok product approval, region, scopes, SDK platform, and separate business credentials where applicable.
- **There is no documented general-purpose public API to submit arbitrary account/video abuse reports into TikTok's moderation queue.** The app provides a guided handoff to TikTok's own reporting flow. It never claims that TikTok received a report.
- No app can guarantee that TikTok warns, restricts, or bans a reported creator.

## Deploy to Vercel
1. Create a Supabase project.
2. Run `supabase/schema.sql` in Supabase SQL Editor.
3. Create a **private** Storage bucket named `report-evidence` (or run SQL policies after creating it).
4. Configure Supabase Auth email OTP and set your deployed site URL + redirect URLs.
5. Copy `.env.example` values into Vercel Project Settings > Environment Variables.
6. Set `NEXT_PUBLIC_APP_URL` and `NEXT_PUBLIC_SITE_URL` to your deployed HTTPS origin.
7. Deploy using the Vercel Next.js preset. Node.js 20.x recommended.
8. Run `npm install`, `npm run typecheck`, and `npm run build` locally before public launch.

## Required environment
- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_ROLE_KEY` (server only)
- `ADMIN_EMAILS` (comma-separated admin emails; also assign `app_metadata.role=admin` in Supabase for SQL admin policies)
- `TOKEN_ENCRYPTION_KEY` (32-byte key encoded as 64 hex chars; generate with `openssl rand -hex 32`)
- `NEXT_PUBLIC_APP_URL`
- `NEXT_PUBLIC_TURNSTILE_SITE_KEY` and `TURNSTILE_SECRET_KEY` (recommended for public launch)
- TikTok OAuth credentials are optional until approved: `TIKTOK_CLIENT_KEY`, `TIKTOK_CLIENT_SECRET`, `TIKTOK_REDIRECT_URI`, `TIKTOK_SCOPES`.

## Security notes
- Never expose service role, TikTok client secret, Turnstile secret, or token encryption key in browser variables.
- Set admin users in Supabase Auth user `app_metadata.role` to `admin`; also add their email to `ADMIN_EMAILS`.
- Storage is private; users can access objects only under their own UUID folder. Admin evidence access uses short-lived signed URLs from a server route.
- Database rate limiting uses an atomic RPC. Add Vercel/WAF rate limiting and CAPTCHA for defense in depth.
- CAPTCHA is optional in local development; configure Cloudflare Turnstile for public deployment.
- Configure email templates, legal pages, data retention and incident response before launch.

## TikTok integrations
See `docs/TIKTOK-INTEGRATIONS.md`. This app does not impersonate TikTok or automate mass reporting.
