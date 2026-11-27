# Plata

Aplicación web de finanzas personales para registrar ingresos y gastos, controlar presupuestos y ver la situación del mes de un vistazo. Funciona en el navegador, para revisar con más espacio, y en el celular, instalable como PWA, para cargar gastos al momento.

> **Estado:** en desarrollo (Sprint 0 — Definición y planificación). *Plata* es un nombre provisorio.

## Sobre el proyecto

Plata es un proyecto personal pensado como pieza de portafolio. Además de construir una aplicación funcional, el objetivo es documentar todo el proceso, desde la idea hasta el lanzamiento: qué se decidió, por qué y cómo se resolvió cada problema.

## Tecnologías

El stack está decidido (ver [ADR-001](docs/DECISIONS.md)):

- Vue 3, Vite, TypeScript y Tailwind CSS
- Supabase (PostgreSQL, autenticación y RLS)
- Vercel para el despliegue
- Git y GitHub

## Funcionalidades planificadas

**MVP**

- Registro e inicio de sesión
- Ingresos y gastos con categorías
- Dashboard con balance mensual y gráfico por categoría
- Filtros por fecha y categoría

**Siguientes etapas**

- Presupuestos con alertas
- Gastos recurrentes
- Metas de ahorro
- Multimoneda (ARS y USD)
- Importación y exportación en CSV
- Modo demo con datos de ejemplo

## Metodología de desarrollo

El proyecto se desarrolla de forma incremental, organizado en sprints con objetivos definidos y una revisión al cierre de cada uno. Al terminar un sprint se actualiza la bitácora, se registran las decisiones tomadas y se crea un tag de Git (`sprint-N`).

## Documentación

- [Roadmap](docs/ROADMAP.md): sprints, objetivos y estado actual.
- [Bitácora de desarrollo](docs/DEVLOG.md): cómo se fue construyendo, entrada por entrada.
- [Registro de decisiones](docs/DECISIONS.md): decisiones técnicas y de alcance, con sus alternativas.
- [Historias de usuario](docs/USER_STORIES.md): el alcance del MVP y sus criterios de aceptación.
- [Modelo de datos](docs/DATABASE.md): diagrama, decisiones de diseño, seguridad y pruebas.
- [Wireframes](docs/WIREFRAMES.md): las pantallas del MVP.
- [Flujo de trabajo con Git](docs/GIT_WORKFLOW.md): ramas, commits y tags.

## Ejecución local

Las instrucciones se agregan en el Sprint 1, cuando exista el proyecto base.

## Autor

Ezequiel

GitHub: [@ezequielfndz](https://github.com/ezequielfndz)
