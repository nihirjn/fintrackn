-- ============================================================
-- Paisa Finance Tracker — Supabase Schema
-- Run this entire file in: Supabase Dashboard > SQL Editor
-- ============================================================

-- Transactions table
create table if not exists public.transactions (
  id                uuid primary key default gen_random_uuid(),
  amount            numeric(12, 2) not null check (amount > 0),
  type              text not null check (type in ('debit', 'credit')),
  merchant          text not null default 'Unknown',
  category          text not null default 'Uncategorized',
  payment_method    text not null default 'Unknown',
  bank              text not null default '',
  raw_sms           text,
  transaction_date  timestamptz not null default now(),
  notes             text,
  is_manual         boolean not null default false,
  created_at        timestamptz not null default now()
);

-- Index for fast date range queries
create index if not exists transactions_date_idx on public.transactions (transaction_date desc);
create index if not exists transactions_type_idx on public.transactions (type);
create index if not exists transactions_category_idx on public.transactions (category);

-- Row Level Security (optional — disable if you're the only user)
-- To keep it simple for personal use, disable RLS:
alter table public.transactions disable row level security;

-- ============================================================
-- Optional: seed a test transaction to verify the setup
-- ============================================================
insert into public.transactions (amount, type, merchant, category, payment_method, bank, notes)
values (499, 'debit', 'Swiggy', 'Food & Dining', 'UPI', 'HDFC', 'Test transaction — delete me');
