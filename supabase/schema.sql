-- ============================================================
-- Jurnal Tempat Makan — Schema Fase 1
-- Tempel seluruh file ini di Supabase Dashboard > SQL Editor,
-- lalu klik "Run". Aman dijalankan ulang (idempotent).
-- ============================================================

-- ---------- 1. TABEL ----------

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  foto_url text not null,
  deskripsi text not null,
  nama_tempat text not null,
  lat double precision not null,
  lng double precision not null,
  rating int not null default 5 check (rating between 1 and 5),
  created_at timestamptz not null default now()
);

create table if not exists public.likes (
  post_id uuid not null references public.posts (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  isi text not null,
  created_at timestamptz not null default now()
);

create index if not exists posts_created_at_idx on public.posts (created_at desc);
create index if not exists likes_post_id_idx on public.likes (post_id);
create index if not exists comments_post_id_idx on public.comments (post_id);

-- ---------- 2. TRIGGER PROFIL OTOMATIS ----------

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, username)
  values (
    new.id,
    coalesce(
      nullif(new.raw_user_meta_data ->> 'username', ''),
      split_part(coalesce(new.email, ''), '@', 1),
      'pengguna'
    )
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- ---------- 3. ROW LEVEL SECURITY ----------

alter table public.profiles enable row level security;
alter table public.posts enable row level security;
alter table public.likes enable row level security;
alter table public.comments enable row level security;

-- profiles
drop policy if exists "profiles_select_public" on public.profiles;
create policy "profiles_select_public" on public.profiles
  for select to anon, authenticated using (true);

drop policy if exists "profiles_insert_owner" on public.profiles;
create policy "profiles_insert_owner" on public.profiles
  for insert to authenticated with check (auth.uid() = id);

drop policy if exists "profiles_update_owner" on public.profiles;
create policy "profiles_update_owner" on public.profiles
  for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "profiles_delete_owner" on public.profiles;
create policy "profiles_delete_owner" on public.profiles
  for delete to authenticated using (auth.uid() = id);

-- posts
drop policy if exists "posts_select_public" on public.posts;
create policy "posts_select_public" on public.posts
  for select to anon, authenticated using (true);

drop policy if exists "posts_insert_owner" on public.posts;
create policy "posts_insert_owner" on public.posts
  for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "posts_update_owner" on public.posts;
create policy "posts_update_owner" on public.posts
  for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "posts_delete_owner" on public.posts;
create policy "posts_delete_owner" on public.posts
  for delete to authenticated using (auth.uid() = user_id);

-- likes
drop policy if exists "likes_select_public" on public.likes;
create policy "likes_select_public" on public.likes
  for select to anon, authenticated using (true);

drop policy if exists "likes_insert_owner" on public.likes;
create policy "likes_insert_owner" on public.likes
  for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "likes_update_owner" on public.likes;
create policy "likes_update_owner" on public.likes
  for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "likes_delete_owner" on public.likes;
create policy "likes_delete_owner" on public.likes
  for delete to authenticated using (auth.uid() = user_id);

-- comments
drop policy if exists "comments_select_public" on public.comments;
create policy "comments_select_public" on public.comments
  for select to anon, authenticated using (true);

drop policy if exists "comments_insert_owner" on public.comments;
create policy "comments_insert_owner" on public.comments
  for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "comments_update_owner" on public.comments;
create policy "comments_update_owner" on public.comments
  for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "comments_delete_owner" on public.comments;
create policy "comments_delete_owner" on public.comments
  for delete to authenticated using (auth.uid() = user_id);

-- ---------- 4. GRANTS ----------

grant usage on schema public to anon, authenticated;
grant select on public.profiles, public.posts, public.likes, public.comments to anon;
grant select, insert, update, delete
  on public.profiles, public.posts, public.likes, public.comments to authenticated;

-- ---------- 5. STORAGE BUCKET + POLICY ----------

insert into storage.buckets (id, name, public)
values ('post-images', 'post-images', true)
on conflict (id) do update set public = true;

drop policy if exists "post_images_select_public" on storage.objects;
create policy "post_images_select_public" on storage.objects
  for select to anon, authenticated using (bucket_id = 'post-images');

drop policy if exists "post_images_insert_authenticated" on storage.objects;
create policy "post_images_insert_authenticated" on storage.objects
  for insert to authenticated with check (bucket_id = 'post-images');

drop policy if exists "post_images_update_owner" on storage.objects;
create policy "post_images_update_owner" on storage.objects
  for update to authenticated
  using (bucket_id = 'post-images' and auth.uid() = owner)
  with check (bucket_id = 'post-images' and auth.uid() = owner);

drop policy if exists "post_images_delete_owner" on storage.objects;
create policy "post_images_delete_owner" on storage.objects
  for delete to authenticated
  using (bucket_id = 'post-images' and auth.uid() = owner);
