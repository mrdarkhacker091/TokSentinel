# Public launch checklist

- Publish privacy notice, terms, abuse contact and retention schedule.
- Collect only information needed to assess the concern.
- Never publicly expose allegations, reporter identity or private evidence.
- Provide access, correction and deletion request processes.
- Private storage bucket; enforce per-user object paths.
- File size/type checks; add malware scanning before staff access.
- Configure Turnstile CAPTCHA and Vercel/WAF rate limiting.
- Configure email verification, MFA for admins and least privilege.
- Assign admin role using Supabase Auth app_metadata, not user-editable metadata.
- Review RLS policies using test accounts before launch.
- Encrypt OAuth access/refresh tokens with a strong key and rotate/revoke on disconnect.
- Maintain audit events for administrator actions and evidence access.
- Do not use AI to decide guilt or automatically submit reports to TikTok.
- Legal/privacy review for every country served.
