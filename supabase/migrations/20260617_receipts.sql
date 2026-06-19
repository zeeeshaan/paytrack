-- PayTrack: receipts with partial payment support.
-- Run in Supabase Dashboard > SQL Editor.

create table if not exists public.receipts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  receipt_number text not null,
  client_name text not null,
  client_email text not null,
  currency text not null default 'USD',
  subtotal numeric(12, 2) not null default 0,
  tax numeric(12, 2) not null default 0,
  total_amount numeric(12, 2) not null default 0,
  amount_paid numeric(12, 2) not null default 0,
  status text not null default 'pending',
  receipt_date date not null default current_date,
  business_name text not null,
  business_email text not null,
  business_logo_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint receipts_status_check check (status in ('paid', 'pending'))
);

create table if not exists public.receipt_line_items (
  id uuid primary key default gen_random_uuid(),
  receipt_id uuid not null references public.receipts (id) on delete cascade,
  name text not null,
  quantity integer not null default 1,
  unit_price numeric(12, 2) not null default 0,
  amount numeric(12, 2) not null default 0,
  sort_order integer not null default 0
);

create index if not exists receipts_user_id_idx on public.receipts (user_id);
create index if not exists receipts_user_date_idx on public.receipts (user_id, receipt_date desc);
create index if not exists receipt_line_items_receipt_id_idx on public.receipt_line_items (receipt_id);

alter table public.receipts enable row level security;
alter table public.receipt_line_items enable row level security;

drop policy if exists "Users can view own receipts" on public.receipts;
drop policy if exists "Users can insert own receipts" on public.receipts;
drop policy if exists "Users can update own receipts" on public.receipts;
drop policy if exists "Users can delete own receipts" on public.receipts;

create policy "Users can view own receipts"
on public.receipts for select to authenticated
using (auth.uid() = user_id);

create policy "Users can insert own receipts"
on public.receipts for insert to authenticated
with check (auth.uid() = user_id);

create policy "Users can update own receipts"
on public.receipts for update to authenticated
using (auth.uid() = user_id);

create policy "Users can delete own receipts"
on public.receipts for delete to authenticated
using (auth.uid() = user_id);

drop policy if exists "Users can view own receipt line items" on public.receipt_line_items;
drop policy if exists "Users can insert own receipt line items" on public.receipt_line_items;
drop policy if exists "Users can update own receipt line items" on public.receipt_line_items;
drop policy if exists "Users can delete own receipt line items" on public.receipt_line_items;

create policy "Users can view own receipt line items"
on public.receipt_line_items for select to authenticated
using (
  exists (
    select 1 from public.receipts r
    where r.id = receipt_id and r.user_id = auth.uid()
  )
);

create policy "Users can insert own receipt line items"
on public.receipt_line_items for insert to authenticated
with check (
  exists (
    select 1 from public.receipts r
    where r.id = receipt_id and r.user_id = auth.uid()
  )
);

create policy "Users can update own receipt line items"
on public.receipt_line_items for update to authenticated
using (
  exists (
    select 1 from public.receipts r
    where r.id = receipt_id and r.user_id = auth.uid()
  )
);

create policy "Users can delete own receipt line items"
on public.receipt_line_items for delete to authenticated
using (
  exists (
    select 1 from public.receipts r
    where r.id = receipt_id and r.user_id = auth.uid()
  )
);
