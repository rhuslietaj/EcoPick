-- Jalankan SEKALI di Supabase Dashboard > SQL Editor > New query > Run.
-- Aman dijalankan ulang.

-- 1) Pastikan aturan tambah profil ada (dipakai simpan profil dan foto)
drop policy if exists "profil: tambah sendiri" on public.profiles;
create policy "profil: tambah sendiri" on public.profiles
  for insert with check (auth.uid() = id);

-- 2) Foto profil: kolom + bucket penyimpanan
alter table public.profiles add column if not exists avatar_url text;

insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do nothing;

drop policy if exists "avatar: baca" on storage.objects;
drop policy if exists "avatar: unggah sendiri" on storage.objects;
drop policy if exists "avatar: ubah sendiri" on storage.objects;
drop policy if exists "avatar: hapus sendiri" on storage.objects;

create policy "avatar: baca" on storage.objects
  for select using (bucket_id = 'avatars');
create policy "avatar: unggah sendiri" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "avatar: ubah sendiri" on storage.objects
  for update to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "avatar: hapus sendiri" on storage.objects
  for delete to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

-- 3) Alamat tersimpan
create table if not exists public.addresses (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  label text not null,
  address text not null,
  is_default boolean not null default false,
  created_at timestamptz not null default now()
);
alter table public.addresses enable row level security;

drop policy if exists "alamat: baca sendiri" on public.addresses;
drop policy if exists "alamat: tambah sendiri" on public.addresses;
drop policy if exists "alamat: ubah sendiri" on public.addresses;
drop policy if exists "alamat: hapus sendiri" on public.addresses;
create policy "alamat: baca sendiri" on public.addresses for select using (auth.uid() = user_id);
create policy "alamat: tambah sendiri" on public.addresses for insert with check (auth.uid() = user_id);
create policy "alamat: ubah sendiri" on public.addresses for update using (auth.uid() = user_id);
create policy "alamat: hapus sendiri" on public.addresses for delete using (auth.uid() = user_id);

-- 4) Masukan dari halaman Bantuan
create table if not exists public.feedback (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  message text not null check (char_length(message) between 3 and 1000),
  created_at timestamptz not null default now()
);
alter table public.feedback enable row level security;

drop policy if exists "masukan: baca sendiri" on public.feedback;
drop policy if exists "masukan: tambah sendiri" on public.feedback;
create policy "masukan: baca sendiri" on public.feedback for select using (auth.uid() = user_id);
create policy "masukan: tambah sendiri" on public.feedback for insert with check (auth.uid() = user_id);
