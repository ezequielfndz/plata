# Wireframes del MVP

La app se usa en el navegador y en el celular (ver [ADR-004](DECISIONS.md)), así que las pantallas se diseñan en dos versiones. La móvil (390 × 844 px) se pensó primero y tiene tres pantallas. La web (1280 px) adapta las dos pantallas principales. Cubren las cinco historias de [USER_STORIES.md](USER_STORIES.md). Los datos son de ejemplo.

Las imágenes exportadas van en `docs/img/sprint-0/` con los nombres `wireframe-dashboard.png`, `wireframe-movimientos.png`, `wireframe-nuevo-movimiento.png`, `wireframe-web-dashboard.png` y `wireframe-web-movimientos.png`.

## Principios de diseño

- **Carga rápida primero.** Registrar un gasto es lo que se hace más seguido, así que tiene un acceso fijo (`+ Nuevo`) en la barra inferior de todas las pantallas.
- **Mobile-first.** Se diseña para el celular y luego se adapta a pantallas grandes.
- **Una sola acción principal por pantalla.**
- **Accesibilidad desde el diseño.** Zonas táctiles de al menos 44 px, etiquetas visibles en todos los campos y contraste suficiente en los textos.
- **Color con sentido.** Un único color de acento; los ingresos se distinguen además por el signo `+`, no solo por el color.

## 1. Dashboard

Historias: US-4 y US-5.

- Selector de mes en la parte superior.
- Tarjeta con el balance del mes, con ingresos y gastos debajo.
- Gastos por categoría: barras ordenadas de mayor a menor, con monto y porcentaje.
- Últimos movimientos, con enlace a la lista completa.
- Si el mes no tiene gastos, el gráfico se reemplaza por un estado vacío.

## 2. Movimientos

Historia: US-3.

- Filtros por rango de fechas y por categoría.
- Lista agrupada por día, del más reciente al más antiguo.
- Cada movimiento muestra nombre, categoría, cuenta y monto.
- Tocar un movimiento abre el formulario en modo edición, con botón Eliminar.
- Sin resultados: estado vacío que invita a cargar el primer movimiento.

## 3. Nuevo movimiento

Historia: US-2.

- Selector Gasto o Ingreso.
- Monto grande, que es lo primero que se completa.
- Categorías como botones, para elegir con un toque en vez de abrir una lista.
- Cuenta, fecha (hoy por defecto) y una nota opcional.
- Botón Guardar fijo al pie de la pantalla.
- Camino mínimo: monto, categoría y Guardar, para llegar a menos de 5 segundos por gasto.
- Si algo falla, se muestra el error y no se pierde lo escrito.

## Versión web (escritorio)

Es la misma aplicación con el mismo contenido y las mismas reglas, adaptada a una pantalla grande. En el celular se usa sobre todo para cargar gastos al momento; en la computadora, para revisar y organizar con más espacio.

**Qué cambia respecto del móvil**

- La barra inferior pasa a una barra lateral con Inicio y Movimientos.
- No hay pantalla aparte para cargar un movimiento: en el dashboard, el formulario queda siempre visible a la derecha. Es la diferencia principal, y sirve a US-2.
- Los movimientos se muestran como tabla, con columnas de fecha, descripción, categoría, cuenta y monto.
- La lista de movimientos tiene un panel de edición a la derecha: al elegir una fila se edita o elimina sin salir de la lista. Eliminar pide confirmación.
- Los filtros de fecha y categoría quedan en una fila sobre la tabla.
- El dashboard muestra balance, ingresos y gastos en tres tarjetas, con el gráfico por categoría al lado del formulario.

**Comportamiento al achicar la ventana.** El diseño es fluido: la barra lateral se apila arriba y los bloques se acomodan en una columna, hasta llegar a la versión móvil. Por eso web y celular comparten un único código.
