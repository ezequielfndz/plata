-- =====================================================================
-- Plata — Migración 0001: esquema inicial
-- Tablas: accounts, categories, transactions
-- Seguridad: RLS activado en todas las tablas (cada usuario ve solo lo suyo)
-- Decisiones relacionadas: ADR-002 (montos en centavos)
-- =====================================================================

-- ---------------------------------------------------------------------
-- Cuentas (efectivo, banco, tarjeta)
-- ---------------------------------------------------------------------
create table public.accounts (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid()
              references auth.users (id) on delete cascade,
  name        text not null check (char_length(btrim(name)) between 1 and 60),
  type        text not null check (type in ('cash', 'bank', 'card')),
  currency    text not null default 'ARS' check (currency ~ '^[A-Z]{3}$'),
  created_at  timestamptz not null default now(),
  -- permite que otras tablas verifiquen que la cuenta es del mismo usuario
  unique (id, user_id)
);

-- ---------------------------------------------------------------------
-- Categorías (de gasto o de ingreso)
-- ---------------------------------------------------------------------
create table public.categories (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid()
              references auth.users (id) on delete cascade,
  name        text not null check (char_length(btrim(name)) between 1 and 40),
  kind        text not null check (kind in ('expense', 'income')),
  created_at  timestamptz not null default now(),
  unique (user_id, kind, name),
  -- permiten claves foráneas compuestas desde transactions
  unique (id, user_id),
  unique (id, kind)
);

-- ---------------------------------------------------------------------
-- Movimientos (ingresos y gastos)
-- amount_cents: entero positivo en centavos; el signo lo da "type"
-- ---------------------------------------------------------------------
create table public.transactions (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null default auth.uid()
               references auth.users (id) on delete cascade,
  account_id   uuid not null,
  category_id  uuid not null,
  type         text not null check (type in ('expense', 'income')),
  amount_cents bigint not null check (amount_cents > 0),
  occurred_on  date not null default current_date,
  note         text check (note is null or char_length(note) <= 280),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),

  -- la cuenta y la categoría deben pertenecer al mismo usuario
  foreign key (account_id, user_id)
    references public.accounts (id, user_id) on delete restrict,
  foreign key (category_id, user_id)
    references public.categories (id, user_id) on delete restrict,
  -- el tipo del movimiento debe coincidir con el tipo de la categoría
  foreign key (category_id, type)
    references public.categories (id, kind) on delete restrict
);

create index transactions_user_date_idx
  on public.transactions (user_id, occurred_on desc);
create index transactions_user_category_idx
  on public.transactions (user_id, category_id);

-- ---------------------------------------------------------------------
-- updated_at automático
-- ---------------------------------------------------------------------
create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger transactions_set_updated_at
  before update on public.transactions
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------
-- Row Level Security: cada usuario accede solo a sus filas
-- ---------------------------------------------------------------------
alter table public.accounts     enable row level security;
alter table public.categories   enable row level security;
alter table public.transactions enable row level security;

create policy "accounts: acceso propio" on public.accounts
  for all to authenticated
  using      ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "categories: acceso propio" on public.categories
  for all to authenticated
  using      ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "transactions: acceso propio" on public.transactions
  for all to authenticated
  using      ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- ---------------------------------------------------------------------
-- Datos iniciales al registrarse un usuario (US-1):
-- cuenta "Efectivo" y categorías por defecto
-- ---------------------------------------------------------------------
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.accounts (user_id, name, type)
  values (new.id, 'Efectivo', 'cash');

  insert into public.categories (user_id, name, kind)
  select new.id, c.name, c.kind
  from (values
    ('Comida',          'expense'),
    ('Transporte',      'expense'),
    ('Vivienda',        'expense'),
    ('Servicios',       'expense'),
    ('Salud',           'expense'),
    ('Entretenimiento', 'expense'),
    ('Compras',         'expense'),
    ('Otros gastos',    'expense'),
    ('Sueldo',          'income'),
    ('Otros ingresos',  'income')
  ) as c (name, kind);

  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
