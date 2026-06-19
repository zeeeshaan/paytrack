-- Add receipt type preference (developer / agency / retail).
alter table public.user_preferences
add column if not exists receipt_mode text;

-- Optional notes on receipts (purpose, project details).
alter table public.receipts
add column if not exists notes text;

alter table public.receipts
add column if not exists project_name text;
