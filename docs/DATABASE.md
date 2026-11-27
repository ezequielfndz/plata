# Modelo de datos

Base de datos PostgreSQL en Supabase. El esquema completo está en [`supabase/migrations/0001_init.sql`](../supabase/migrations/0001_init.sql).

## Diagrama

```mermaid
erDiagram
    AUTH_USERS ||--o{ ACCOUNTS : "tiene"
    AUTH_USERS ||--o{ CATEGORIES : "tiene"
    AUTH_USERS ||--o{ TRANSACTIONS : "registra"
    ACCOUNTS ||--o{ TRANSACTIONS : "origen"
    CATEGORIES ||--o{ TRANSACTIONS : "clasifica"

    ACCOUNTS {
        uuid id PK
        uuid user_id FK
        text name
        text type "cash, bank, card"
        text currency "ARS por defecto"
    }
    CATEGORIES {
        uuid id PK
        uuid user_id FK
        text name
        text kind "expense, income"
    }
    TRANSACTIONS {
        uuid id PK
        uuid user_id FK
        uuid account_id FK
        uuid category_id FK
        text type "expense, income"
        bigint amount_cents "entero positivo"
        date occurred_on
        text note
    }
```

Versión en imagen: [`img/sprint-0/database-erd.png`](img/sprint-0/database-erd.png).

## Tablas

| Tabla | Para qué sirve |
| --- | --- |
| `accounts` | Dónde está el dinero: efectivo, banco o tarjeta. Cada cuenta tiene una moneda (ARS por defecto). |
| `categories` | Cómo se clasifica un movimiento. Cada categoría es de gasto o de ingreso. |
| `transactions` | Cada ingreso o gasto: monto, fecha, cuenta, categoría y una nota opcional. |

Los usuarios los gestiona Supabase Auth (`auth.users`); no hay una tabla propia de perfiles porque el MVP no la necesita.

## Decisiones de diseño

**Montos en centavos (ADR-002).** `amount_cents` es un entero siempre positivo. El signo lo da `type`: un gasto de $3.500,00 se guarda como `350000` con `type = 'expense'`. Así los totales son exactos.

**La moneda vive en la cuenta.** Cada cuenta tiene una `currency`, y los movimientos heredan la de su cuenta. No hace falta tocar el esquema para soportar USD en el Sprint 6: alcanza con crear una cuenta en dólares. El criterio de conversión se decide y documenta en ese sprint.

**Integridad entre usuarios.** Un movimiento no puede apuntar a la cuenta ni a la categoría de otro usuario. Esto no se deja solo a las políticas RLS: se garantiza con claves foráneas compuestas (`account_id, user_id` y `category_id, user_id`). Así, aunque una política se escribiera mal, la base de datos rechazaría el dato.

**Coherencia de tipo.** El `type` de un movimiento debe coincidir con el `kind` de su categoría. Una clave foránea compuesta (`category_id, type`) impide, por ejemplo, registrar un gasto en la categoría "Sueldo".

**Borrado protegido.** No se puede borrar una cuenta o categoría que tenga movimientos (`on delete restrict`). Es más seguro que perder historial sin querer. Si se elimina un usuario, se borran en cascada todos sus datos.

**Datos iniciales.** Al registrarse un usuario, un trigger crea la cuenta "Efectivo" y 10 categorías por defecto (8 de gasto y 2 de ingreso), lo que cubre el último criterio de aceptación de US-1.

## Seguridad (RLS)

Las tres tablas tienen Row Level Security activado, con una política por tabla: un usuario autenticado solo puede leer y escribir las filas donde `user_id` es el suyo. La política se usa tanto para consultar (`using`) como para insertar y modificar (`with check`), y evalúa `auth.uid()` mediante `(select auth.uid())` para que Postgres lo calcule una sola vez por consulta.

## Pruebas

El script [`supabase/tests/0001_rls_isolation.sql`](../supabase/tests/0001_rls_isolation.sql) verifica el aislamiento entre usuarios. Se corrió en un PostgreSQL 16 local, con un esquema `auth` simulado, y estos fueron los resultados:

| Prueba | Resultado |
| --- | --- |
| Al registrarse, cada usuario recibe 1 cuenta y 10 categorías | Correcto |
| Un usuario inserta un gasto válido | Correcto |
| Gasto en una categoría de ingreso | Rechazado por clave foránea |
| Monto igual a cero | Rechazado por restricción `check` |
| Un usuario consulta los movimientos de otro | 0 filas |
| Un usuario ve solo sus cuentas y categorías | 1 y 10 |
| Crear una cuenta a nombre de otro usuario | Rechazado por RLS |
| Borrar movimientos de otro usuario | 0 filas afectadas |
| Movimiento con cuenta y categoría de otro usuario, saltando RLS | Rechazado por clave foránea compuesta |
| `updated_at` cambia al editar un movimiento | Correcto |

Esta prueba se repetirá contra el proyecto real de Supabase en el Sprint 2, y el resultado se registrará en la bitácora.

## Qué queda para más adelante

| Sprint | Cambio previsto en el modelo |
| --- | --- |
| 5 | Tablas `budgets` y `recurring_transactions` |
| 6 | Tabla `goals`; criterio de cotización ARS/USD |
