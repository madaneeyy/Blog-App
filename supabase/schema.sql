-- Run once in the Supabase SQL editor of a new project.
-- Creates the tables, storage bucket and access rules the app expects.

-- Profiles: one row per user, filled automatically on sign-up.
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  name text not null default '',
  updated_at timestamptz default now()
);

alter table public.profiles enable row level security;

create policy "Profiles are readable by everyone"
  on public.profiles for select using (true);

create policy "Users can update their own profile"
  on public.profiles for update using (auth.uid() = id);

-- Copies the name given at sign-up (auth metadata) into profiles.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'name', ''));
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Blogs: poster_id points at profiles, so the feed can join the poster's name.
create table public.blogs (
  id uuid primary key,
  poster_id uuid not null references public.profiles (id) on delete cascade,
  title text not null,
  content text not null,
  image_url text not null,
  topics text[] not null default '{}',
  updated_at timestamptz not null default now()
);

alter table public.blogs enable row level security;

create policy "Blogs are readable by everyone"
  on public.blogs for select using (true);

create policy "Users can publish as themselves"
  on public.blogs for insert with check (auth.uid() = poster_id);

create policy "Users can edit their own blogs"
  on public.blogs for update using (auth.uid() = poster_id);

create policy "Users can delete their own blogs"
  on public.blogs for delete using (auth.uid() = poster_id);

-- Cover images: a public bucket; only signed-in users can upload.
insert into storage.buckets (id, name, public)
values ('blog_images', 'blog_images', true);

create policy "Cover images are readable by everyone"
  on storage.objects for select using (bucket_id = 'blog_images');

create policy "Signed-in users can upload cover images"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'blog_images');
