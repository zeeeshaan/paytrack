-- Ensure businesses table stores default currency for the app.
alter table public.businesses
add column if not exists currency text not null default 'USD';
