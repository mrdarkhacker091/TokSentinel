# TikTok integrations and actual boundaries

| Product | Purpose | v2.0 status |
|---|---|---|
| Embed Videos | Embed eligible public videos | Basic embed component included |
| Login Kit | TikTok authentication | OAuth scaffold with encrypted token storage |
| Display API | Authorized profile/video display | Requires approved scopes; endpoint/UI pending |
| Data Portability API | Transfer eligible user's data with consent | Region/eligibility restrictions; adapter pending |
| Green Screen Kit | Green-screen creative experience | Requires supported platform SDK; not server API |
| Commercial Content API | Eligible commercial-content transparency data | Approval/access and connector pending |
| Research API | Approved research access | Eligibility restricted; not enabled |
| Content Posting API | Publish for authorized users | Requires approval and scopes; not needed for safety reporting |
| Share Kit | Share content to TikTok | Platform-specific work pending |

## Direct safety reports
There is no documented general-purpose public endpoint for submitting arbitrary reports against any TikTok account/video into TikTok's moderation queue. This project provides evidence organization and a user-guided handoff to TikTok's own reporting UI. It must not scrape private systems, automate mass reporting, or claim TikTok received a complaint without a confirmation from TikTok.

Official references:
- https://developers.tiktok.com/doc/
- https://developers.tiktok.com/
- https://support.tiktok.com/
