-- Expense Tracker — Supabase schema
-- Run this in the Supabase dashboard → SQL Editor → New query → Run.
-- It creates the tables and Row-Level Security so each signed-in user
-- can only read/write their own rows.

-- =========================================================
-- Tables
-- =========================================================
-- Primary ledger: income, expense, and transfer entries.
create table if not exists public.transactions (
  id             text primary key,                                -- client-generated id
  user_id        uuid not null references auth.users(id) on delete cascade,
  type           text not null default 'expense',                 -- income | expense | transfer
  title          text not null,
  amount         double precision not null,
  date           timestamptz not null,
  category_id    text not null,
  payment_method text not null default 'cash',                    -- cash | card | bank | upi
  note           text,
  receipt_url    text,
  account_id     text,                                             -- owning account (source for a transfer)
  transfer_account_id text,                                        -- destination account for a transfer
  updated_at     timestamptz not null default now()
);

-- For installs created before Phase 2, add the new columns if missing.
alter table public.transactions add column if not exists account_id text;
alter table public.transactions add column if not exists transfer_account_id text;

-- Legacy table from the first integration. Kept here (optional) only if you
-- already created it; the app now uses `transactions` instead. Safe to drop:
--   drop table if exists public.expenses;
create table if not exists public.expenses (
  id          text primary key,                                   -- client-generated id
  user_id     uuid not null references auth.users(id) on delete cascade,
  title       text not null,
  amount      double precision not null,
  date        timestamptz not null,
  category_id text not null,
  updated_at  timestamptz not null default now()
);

-- Money containers: cash, bank, cards, wallets, custom.
create table if not exists public.accounts (
  id              text primary key,
  user_id         uuid not null references auth.users(id) on delete cascade,
  name            text not null,
  type            text not null,                                   -- cash | bank | savings | creditCard | debitCard | wallet | other
  opening_balance double precision not null default 0,
  updated_at      timestamptz not null default now()
);

-- Budgets changed shape in Phase 2 (now category_id + period). Drop the old
-- Phase-1 placeholder table if present, then create the new one.
drop table if exists public.budgets cascade;
create table if not exists public.budgets (
  id          text primary key,
  user_id     uuid not null references auth.users(id) on delete cascade,
  category_id text,                                                -- null = overall budget
  period      text not null default 'monthly',                     -- weekly | monthly
  amount      double precision not null,
  updated_at  timestamptz not null default now()
);

-- Optional: custom categories (not yet used by the app).
create table if not exists public.categories (
  id         text primary key,
  user_id    uuid not null references auth.users(id) on delete cascade,
  name       text not null,
  icon       text not null,
  updated_at timestamptz not null default now()
);

-- Recurring subscriptions (Netflix, Spotify, …).
create table if not exists public.subscriptions (
  id                text primary key,
  user_id           uuid not null references auth.users(id) on delete cascade,
  name              text not null,
  amount            double precision not null,
  cycle             text not null default 'monthly',               -- monthly | yearly
  category_id       text not null,
  next_payment_date timestamptz not null,
  is_active         boolean not null default true,
  updated_at        timestamptz not null default now()
);

-- Savings goals (emergency fund, vacation, …).
create table if not exists public.savings_goals (
  id            text primary key,
  user_id       uuid not null references auth.users(id) on delete cascade,
  name          text not null,
  target_amount double precision not null,
  saved_amount  double precision not null default 0,
  target_date   timestamptz,
  updated_at    timestamptz not null default now()
);

-- Bills & payment reminders.
create table if not exists public.bills (
  id             text primary key,
  user_id        uuid not null references auth.users(id) on delete cascade,
  name           text not null,
  amount         double precision not null,
  type           text not null,
  due_date       timestamptz not null,
  is_recurring   boolean not null default false,
  last_paid_date timestamptz,
  updated_at     timestamptz not null default now()
);

-- Debts & loans (borrowed / lent).
create table if not exists public.debts (
  id            text primary key,
  user_id       uuid not null references auth.users(id) on delete cascade,
  counterparty  text not null,
  direction     text not null,                                     -- iOwe | owedToMe
  principal     double precision not null,
  outstanding   double precision not null,
  interest_rate double precision not null default 0,
  due_date      timestamptz,
  updated_at    timestamptz not null default now()
);

create index if not exists transactions_user_id_idx  on public.transactions(user_id);
create index if not exists expenses_user_id_idx      on public.expenses(user_id);
create index if not exists accounts_user_id_idx      on public.accounts(user_id);
create index if not exists budgets_user_id_idx        on public.budgets(user_id);
create index if not exists categories_user_id_idx    on public.categories(user_id);
create index if not exists subscriptions_user_id_idx on public.subscriptions(user_id);
create index if not exists savings_goals_user_id_idx on public.savings_goals(user_id);
create index if not exists bills_user_id_idx         on public.bills(user_id);
create index if not exists debts_user_id_idx         on public.debts(user_id);

-- =========================================================
-- Row-Level Security
-- =========================================================
alter table public.transactions  enable row level security;
alter table public.expenses      enable row level security;
alter table public.accounts      enable row level security;
alter table public.budgets       enable row level security;
alter table public.categories    enable row level security;
alter table public.subscriptions enable row level security;
alter table public.savings_goals enable row level security;
alter table public.bills         enable row level security;
alter table public.debts         enable row level security;

-- `drop policy if exists` makes this script safe to re-run.
drop policy if exists "Users manage their own transactions" on public.transactions;
create policy "Users manage their own transactions"
  on public.transactions for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users manage their own accounts" on public.accounts;
create policy "Users manage their own accounts"
  on public.accounts for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users manage their own expenses" on public.expenses;
create policy "Users manage their own expenses"
  on public.expenses for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users manage their own categories" on public.categories;
create policy "Users manage their own categories"
  on public.categories for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users manage their own budgets" on public.budgets;
create policy "Users manage their own budgets"
  on public.budgets for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users manage their own subscriptions" on public.subscriptions;
create policy "Users manage their own subscriptions"
  on public.subscriptions for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users manage their own savings_goals" on public.savings_goals;
create policy "Users manage their own savings_goals"
  on public.savings_goals for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users manage their own bills" on public.bills;
create policy "Users manage their own bills"
  on public.bills for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users manage their own debts" on public.debts;
create policy "Users manage their own debts"
  on public.debts for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
