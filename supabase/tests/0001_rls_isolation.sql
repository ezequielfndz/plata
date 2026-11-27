-- Prueba de aislamiento entre usuarios (RLS + claves foráneas compuestas)
--
-- Cómo correrla en un Postgres local (no en Supabase):
--   1. psql -f local_auth_stub.sql                 (simula el esquema auth de Supabase)
--   2. psql -f ../migrations/0001_init.sql
--   3. psql -f 0001_rls_isolation.sql
--
-- Cada bloque indica el resultado esperado.

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'a@x'),
  ('22222222-2222-2222-2222-222222222222', 'b@x');

\echo '--- Al registrarse: 1 cuenta y 10 categorías por usuario'
select u.email,
       (select count(*) from public.accounts a where a.user_id = u.id)   as cuentas,
       (select count(*) from public.categories c where c.user_id = u.id) as categorias
from auth.users u order by 1;

set role authenticated;
set request.jwt.sub = '11111111-1111-1111-1111-111111111111';

\echo '--- A inserta un gasto válido (esperado: INSERT 0 1)'
insert into public.transactions (account_id, category_id, type, amount_cents, note)
select (select id from public.accounts limit 1),
       (select id from public.categories where name = 'Comida'),
       'expense', 350000, 'super';

\echo '--- A: tipo de movimiento distinto al de la categoría (esperado: error FK)'
insert into public.transactions (account_id, category_id, type, amount_cents)
select (select id from public.accounts limit 1),
       (select id from public.categories where name = 'Sueldo'),
       'expense', 100;

\echo '--- A: monto 0 (esperado: error CHECK)'
insert into public.transactions (account_id, category_id, type, amount_cents)
select (select id from public.accounts limit 1),
       (select id from public.categories where name = 'Comida'),
       'expense', 0;

set request.jwt.sub = '22222222-2222-2222-2222-222222222222';

\echo '--- B ve movimientos de A (esperado: 0)'
select count(*) from public.transactions;

\echo '--- B ve solo sus cuentas y categorías (esperado: 1 y 10)'
select (select count(*) from public.accounts)   as cuentas,
       (select count(*) from public.categories) as categorias;

\echo '--- B intenta crear una cuenta a nombre de A (esperado: error RLS)'
insert into public.accounts (user_id, name, type)
values ('11111111-1111-1111-1111-111111111111', 'hack', 'cash');

\echo '--- B intenta borrar movimientos (esperado: DELETE 0)'
delete from public.transactions;

reset role;

\echo '--- Los datos de A siguen intactos (esperado: 1)'
select count(*) from public.transactions;

\echo '--- Clave foránea compuesta: movimiento de B con cuenta y categoría de A, saltando RLS (esperado: error FK)'
insert into public.transactions (user_id, account_id, category_id, type, amount_cents)
select '22222222-2222-2222-2222-222222222222',
       (select id from public.accounts   where user_id = '11111111-1111-1111-1111-111111111111'),
       (select id from public.categories where user_id = '11111111-1111-1111-1111-111111111111' and name = 'Comida'),
       'expense', 100;
