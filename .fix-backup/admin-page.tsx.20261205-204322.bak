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
