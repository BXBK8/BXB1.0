create table if not exists public.sales_applications (
  id text primary key,
  name text not null,
  country text not null,
  email text not null,
  linkedin_url text not null default '',
  sales_experience text not null default '',
  created_at timestamptz not null default now()
);

alter table public.sales_applications enable row level security;

revoke all on public.sales_applications from anon, authenticated;
grant insert on public.sales_applications to anon, authenticated;

drop policy if exists "Public insert sales_applications" on public.sales_applications;
create policy "Public insert sales_applications"
  on public.sales_applications
  for insert
  with check (true);

create or replace function public.admin_get_sales_applications(p_admin_id text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
begin
  perform public._assert_admin(p_admin_id);
  return coalesce(
    (select jsonb_agg(to_jsonb(s) order by s.created_at desc)
     from public.sales_applications s),
    '[]'::jsonb
  );
end;
$$;

create or replace function public.admin_delete_sales_application(p_admin_id text, p_id text)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  perform public._assert_admin(p_admin_id);
  delete from public.sales_applications where id = p_id;
end;
$$;

revoke all on function public.admin_get_sales_applications(text) from public, anon, authenticated;
revoke all on function public.admin_delete_sales_application(text, text) from public, anon, authenticated;

grant execute on function public.admin_get_sales_applications(text) to anon, authenticated;
grant execute on function public.admin_delete_sales_application(text, text) to anon, authenticated;