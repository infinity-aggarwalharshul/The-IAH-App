create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null check (char_length(full_name) between 1 and 120),
  department text not null check (char_length(department) between 1 and 120),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "Users read their own profile"
  on public.profiles for select to authenticated
  using ((select auth.uid()) = id);

create policy "Users update their own profile"
  on public.profiles for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

revoke all on public.profiles from anon, public;
grant select on public.profiles to authenticated;
grant update (full_name, department) on public.profiles to authenticated;

create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, department)
  values (
    new.id,
    left(coalesce(new.raw_user_meta_data ->> 'full_name', ''), 120),
    left(coalesce(new.raw_user_meta_data ->> 'department', ''), 120)
  );
  return new;
end;
$$;

revoke execute on function public.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create table public.vault_files (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  object_path text not null unique,
  original_name text not null check (char_length(original_name) between 1 and 255),
  byte_size bigint not null check (byte_size between 0 and 10485760),
  created_at timestamptz not null default now(),
  check (split_part(object_path, '/', 1) = user_id::text)
);

create index vault_files_user_created_idx
  on public.vault_files (user_id, created_at desc);

alter table public.vault_files enable row level security;

create policy "Users read their own file metadata"
  on public.vault_files for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "Users add their own file metadata"
  on public.vault_files for insert to authenticated
  with check (
    (select auth.uid()) = user_id
    and split_part(object_path, '/', 1) = (select auth.uid())::text
  );

create policy "Users delete their own file metadata"
  on public.vault_files for delete to authenticated
  using ((select auth.uid()) = user_id);

revoke all on public.vault_files from anon, public;
grant select, insert, delete on public.vault_files to authenticated;

insert into storage.buckets (id, name, public, file_size_limit)
values ('user-vault', 'user-vault', false, 10485760)
on conflict (id) do update
set public = false, file_size_limit = 10485760;

create policy "Users read files in their own vault"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'user-vault'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "Users upload files to their own vault"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'user-vault'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "Users delete files in their own vault"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'user-vault'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
