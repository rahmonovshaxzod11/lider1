-- Lider qizlar: Supabase sozlamasi. Supabase -> SQL Editor ga qo'yib, Run bosing.
create table if not exists public.members(
 id text primary key default gen_random_uuid()::text,
 name text not null check (char_length(name) between 3 and 80),
 phone text not null check (char_length(phone) between 9 and 25),
 project text not null check (project in ('rus','eng','book','biz','soft')),
 role text not null default 'member' check (role in ('member','coordinator')),
 photo text not null default '' check (char_length(photo) < 400),
 cert text not null default '',
 status text not null default 'pending' check (status in ('pending','approved')),
 created_at timestamptz not null default now()
);
alter table public.members enable row level security;

-- Hamma ro'yxatdan o'ta oladi, lekin faqat "pending" holatida
create policy "register" on public.members for insert to anon, authenticated with check (status = 'pending');
-- Faqat admin (tizimga kirgan) hammasini ko'radi, tasdiqlaydi, o'chiradi
create policy "admin read" on public.members for select to authenticated using (true);
create policy "admin update" on public.members for update to authenticated using (true) with check (true);
create policy "admin delete" on public.members for delete to authenticated using (true);

-- Saytda ochiq ko'rinadigan qism: telefon raqamsiz, faqat tasdiqlanganlar
create or replace view public.public_members as
 select id, name, project, role, photo, cert, created_at from public.members where status = 'approved';
grant select on public.public_members to anon, authenticated;
-- Jadvalga API orqali kirish huquqini berish (RLS qoidalari baribir amal qiladi)
grant usage on schema public to anon, authenticated;
grant insert on public.members to anon, authenticated;
grant select, update, delete on public.members to authenticated;
grant select on public.public_members to anon, authenticated;
