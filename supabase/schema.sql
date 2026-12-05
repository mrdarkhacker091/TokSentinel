create extension if not exists pgcrypto;
create table if not exists public.reports(
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 creator_username text not null,
 profile_url text not null,
 content_url text,
 category text not null,
 description text not null,
 status text not null default 'received' check(status in ('received','needs_information','under_review','closed')),
 duplicate_fingerprint text,
 is_possible_duplicate boolean not null default false,
 admin_note text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index if not exists reports_user_created_idx on public.reports(user_id,created_at desc);
create index if not exists reports_fingerprint_idx on public.reports(duplicate_fingerprint);
create table if not exists public.evidence(
 id uuid primary key default gen_random_uuid(),
 report_id uuid not null references public.reports(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 storage_path text not null unique,
 original_filename text not null,
 mime_type text,
 size_bytes bigint,
 uploaded_at timestamptz not null default now()
);
create table if not exists public.audit_logs(
 id uuid primary key default gen_random_uuid(),
 actor_user_id uuid references auth.users(id) on delete set null,
 action text not null,
 target_type text not null,
 target_id text,
 metadata jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now()
);
create table if not exists public.tiktok_connections(
 user_id uuid primary key references auth.users(id) on delete cascade,
 access_token_enc text not null,
 refresh_token_enc text,
 expires_at timestamptz,
 scope text,
 open_id text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table if not exists public.rate_limits(
 rate_key text primary key,
 window_started_at timestamptz not null,
 request_count integer not null default 0
);
create or replace function public.consume_rate_limit(p_key text,p_limit integer,p_window_seconds integer)
returns boolean language plpgsql security definer set search_path=public as $$
declare allowed boolean;
begin
 insert into rate_limits(rate_key,window_started_at,request_count) values(p_key,now(),1)
 on conflict(rate_key) do update set
 request_count=case when rate_limits.window_started_at < now()-(p_window_seconds||' seconds')::interval then 1 else rate_limits.request_count+1 end,
 window_started_at=case when rate_limits.window_started_at < now()-(p_window_seconds||' seconds')::interval then now() else rate_limits.window_started_at end;
 select request_count<=p_limit into allowed from rate_limits where rate_key=p_key;
 return allowed;
end;$$;
revoke all on function public.consume_rate_limit(text,integer,integer) from public;
grant execute on function public.consume_rate_limit(text,integer,integer) to service_role;
alter table public.reports enable row level security;
alter table public.evidence enable row level security;
alter table public.audit_logs enable row level security;
alter table public.tiktok_connections enable row level security;
alter table public.rate_limits enable row level security;
create policy "report owners read" on public.reports for select to authenticated using(auth.uid()=user_id);
create policy "report owners insert" on public.reports for insert to authenticated with check(auth.uid()=user_id);
create policy "report owners delete" on public.reports for delete to authenticated using(auth.uid()=user_id);
create policy "evidence owners read" on public.evidence for select to authenticated using(auth.uid()=user_id);
create policy "evidence owners insert" on public.evidence for insert to authenticated with check(auth.uid()=user_id);
create policy "users own TikTok connection" on public.tiktok_connections for select to authenticated using(auth.uid()=user_id);
create policy "no client audit reads" on public.audit_logs for select to authenticated using(false);
create policy "no client rate reads" on public.rate_limits for select to authenticated using(false);
-- Storage: create private bucket report-evidence in Supabase Storage UI.
-- Storage object names must begin with auth.uid()::text.
create policy "evidence storage owner read" on storage.objects for select to authenticated using(bucket_id='report-evidence' and (storage.foldername(name))[1]=auth.uid()::text);
create policy "evidence storage owner upload" on storage.objects for insert to authenticated with check(bucket_id='report-evidence' and (storage.foldername(name))[1]=auth.uid()::text);
create policy "evidence storage owner delete" on storage.objects for delete to authenticated using(bucket_id='report-evidence' and (storage.foldername(name))[1]=auth.uid()::text);
