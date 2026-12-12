-- Intsinzi Exam Lab: database schema. Paste into Supabase > SQL Editor > Run (or apply with `supabase db push`).
create table if not exists settings(k text primary key, v text not null);
create table if not exists payments(
  id uuid primary key, product text not null, grp text not null, amount integer not null,
  network text, phone_mask text, txref text unique,
  status text not null default 'PENDING', receipt text, used boolean not null default false, cred text,
  created bigint not null, updated bigint);
create table if not exists subs(
  id bigint generated always as identity primary key, username text unique not null, salt text not null, hash text not null,
  grp text not null, label text default '', payment_id uuid, starts bigint not null, expires bigint not null, revoked boolean not null default false);
create table if not exists uses(sid bigint not null, ts bigint not null);
create index if not exists uses_idx on uses(sid, ts);
create index if not exists payments_idx on payments(status, created desc);

-- Lock everything: only the Edge Function (service role) may touch the data. Browsers using the public key get nothing.
alter table settings enable row level security;
alter table payments enable row level security;
alter table subs enable row level security;
alter table uses enable row level security;
revoke all on settings, payments, subs, uses from anon, authenticated;

create or replace function admin_stats(day bigint) returns json language sql security definer set search_path = public as $$
  select json_build_object(
    'total',   (select json_build_object('rev', coalesce(sum(amount),0), 'n', count(*)) from payments where status='SUCCESSFUL'),
    'today',   (select json_build_object('rev', coalesce(sum(amount),0), 'n', count(*)) from payments where status='SUCCESSFUL' and updated >= day),
    'pending', (select count(*) from payments where status='PENDING'),
    'byProduct',(select coalesce(json_agg(x),'[]'::json) from (select product, count(*) n, sum(amount) rev from payments where status='SUCCESSFUL' group by product) x));
$$;
revoke execute on function admin_stats(bigint) from public, anon, authenticated;
grant execute on function admin_stats(bigint) to service_role;
