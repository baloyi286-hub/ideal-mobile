-- Run in a NEW Supabase project dedicated to iDeal Mobile SA.
create table if not exists public.store_admins (user_id uuid primary key references auth.users(id) on delete cascade);
create table if not exists public.products (
 id uuid primary key default gen_random_uuid(),
 model text not null,
 range text not null check (range in ('Premium','Popular','Affordable')),
 storage text not null,
 colour text not null,
 condition text not null check (condition in ('Brand New','Pre-owned')),
 battery_health integer check (battery_health between 0 and 100),
 price numeric(12,2),
 in_stock boolean not null default false,
 image_url text,
 created_at timestamptz not null default now()
);
alter table public.store_admins enable row level security;
alter table public.products enable row level security;
create policy "Everyone can view products" on public.products for select to anon, authenticated using (true);
create policy "Admins can insert products" on public.products for insert to authenticated with check (exists(select 1 from public.store_admins where user_id=(select auth.uid())));
create policy "Admins can edit products" on public.products for update to authenticated using (exists(select 1 from public.store_admins where user_id=(select auth.uid()))) with check (exists(select 1 from public.store_admins where user_id=(select auth.uid())));
create policy "Admins can remove products" on public.products for delete to authenticated using (exists(select 1 from public.store_admins where user_id=(select auth.uid())));
create policy "Admin can view own access" on public.store_admins for select to authenticated using (user_id=(select auth.uid()));
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('product-images','product-images',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;
create policy "Public product photos" on storage.objects for select to anon,authenticated using (bucket_id='product-images');
create policy "Admins upload product photos" on storage.objects for insert to authenticated with check (bucket_id='product-images' and exists(select 1 from public.store_admins where user_id=(select auth.uid())));
create policy "Admins delete product photos" on storage.objects for delete to authenticated using (bucket_id='product-images' and exists(select 1 from public.store_admins where user_id=(select auth.uid())));
-- After creating an Auth user, grant access explicitly:
-- insert into public.store_admins(user_id) values ('YOUR_AUTH_USER_UUID');
