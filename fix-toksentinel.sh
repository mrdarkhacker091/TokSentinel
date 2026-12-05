#!/usr/bin/env bash
set -Eeuo pipefail

# Run this script from the root of your TokSentinel Git repository.
ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || {
  echo "ERROR: Run this from inside your TokSentinel Git repository."
  exit 1
}
cd "$ROOT"

for f in package.json lib/tiktok.ts app/admin/page.tsx; do
  [[ -f "$f" ]] || { echo "ERROR: Missing $f. Are you in the TokSentinel project?"; exit 1; }
done

mkdir -p .fix-backup
timestamp="$(date +%Y%m%d-%H%M%S)"
cp lib/tiktok.ts ".fix-backup/tiktok.ts.$timestamp.bak"
cp app/admin/page.tsx ".fix-backup/admin-page.tsx.$timestamp.bak"

cat > lib/tiktok.ts <<'TS'
/** Validate TikTok URLs before using them in embeds or report metadata. */
export function safeTikTokUrl(input: string): string | null {
  try {
    const url = new URL(input);
    return /(^|\.)tiktok\.com$/i.test(url.hostname) ? url.toString() : null;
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
TS

cat > app/admin/page.tsx <<'TSX'
import Nav from "@/components/Nav";
import AdminReportActions from "@/components/AdminReportActions";
import UserManagement from "@/components/UserManagement";
import { requireAdmin } from "@/lib/security";
import { adminSupabase } from "@/lib/supabase";

export default async function AdminPage() {
  const { ok } = await requireAdmin();

  if (!ok) {
    return (
      <main className="wrap">
        <Nav />
        <h1>Admin access required</h1>
        <p className="muted">
          Configure ADMIN_EMAILS and set app_metadata.role=admin in Supabase Auth.
        </p>
      </main>
    );
  }

  const supabase = adminSupabase();
  const { data: reports } = await supabase
    .from("reports")
    .select("id,creator_username,category,status,created_at,is_possible_duplicate")
    .order("created_at", { ascending: false })
    .limit(100);

  const { data: logs } = await supabase
    .from("audit_logs")
    .select("action,created_at,target_type,target_id")
    .order("created_at", { ascending: false })
    .limit(30);

  return (
    <main className="wrap">
      <Nav />
      <h1>Administrator console</h1>
      <p className="muted">
        Review allegations carefully. A report is not proof of wrongdoing.
      </p>

      <h2>Recent reports</h2>
      {(reports ?? []).map((report) => (
        <article
          className="panel"
          key={report.id}
          style={{ margin: "10px 0" }}
        >
          <b>{report.creator_username}</b>
          <p className="muted">
            {report.category} · {report.status} · {report.id}
          </p>
          {report.is_possible_duplicate && (
            <span className="pill">Possible duplicate</span>
          )}
          <p>
            <a href={`/reports/${report.id}`}>Open report</a>
          </p>
          <AdminReportActions id={report.id} status={report.status} />
        </article>
      ))}

      <h2>Recent audit events</h2>
      {(logs ?? []).map((log, index) => (
        <p className="muted" key={`${log.created_at}-${index}`}>
          {log.action} · {log.target_type} · {new Date(log.created_at).toLocaleString()}
        </p>
      ))}

      <UserManagement />
    </main>
  );
}
TSX

echo "== Installing dependencies =="
npm install --no-audit --no-fund

echo "== TypeScript check =="
npm run typecheck

echo "== Production build =="
npm run build

echo "== Git commit and push =="
if ! git remote get-url origin >/dev/null 2>&1; then
  echo "ERROR: No Git remote named origin. Fixes are applied and tests passed, but nothing was pushed."
  exit 2
fi

if git diff --quiet -- lib/tiktok.ts app/admin/page.tsx; then
  echo "No file changes to commit."
else
  git add lib/tiktok.ts app/admin/page.tsx
  git commit --only -m "Fix TikTok URL regex and admin JSX" -- lib/tiktok.ts app/admin/page.tsx
fi
branch="$(git branch --show-current)"
if [[ -z "$branch" ]]; then
  echo "ERROR: Detached HEAD. Fixes are committed if applicable, but push was skipped."
  exit 3
fi
git push -u origin "$branch"
echo "SUCCESS: typecheck and production build passed; changes pushed to origin/$branch."
