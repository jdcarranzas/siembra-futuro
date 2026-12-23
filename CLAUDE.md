# Siembra Futuro

@AGENTS.md

Línea de tiempo de trámites, colegios y becas para padres en Colombia. Un motor determinista decide; la IA solo explica, con cita literal.

`AGENTS.md` (importado arriba) es el manual del dominio y manda en capas, privacidad, specs y skills. Este archivo solo
agrega lo necesario para adoptar el estándar (`../CLAUDE.md` → `ci-standard/STANDARD.md`).

**Estado:** tanda 01 cerrada; no hay tanda 02 escrita. Las historias y las decisiones D1–D7 están en `docs/historias/tanda-01.md`.

## Reglas

- **Perfil: service.** Workflow `infra.yml@v1`: los gates de código son recetas del `justfile`.
- **Sin nombres, correos, usuarios ni cuentas de terceros** en archivos, nombres de archivo, ramas, commits, PRs ni releases. Los otros dos
  integrantes son **Compañero 1** y **Compañero 2** (*Teammate 1* y *Teammate 2* en inglés). No enlazar el repo original.
- **Antes de cada push:** `uv run --no-project .privado/reescribir_historial.py --verificar` debe decir `0 nombres`.
- **`.privado/` nunca se versiona ni se cita.** Contiene los nombres que se quitan. No copiar su contenido a un commit, un PR ni un log.
- **`../siembra-futuro` es el original, de solo lectura.** Solo lo lee el guion de SF-01. No abrir su `.env`.
- **La aplicación no cambia de comportamiento** en esta tanda: `src/` solo recibe formato. No se editan `docs/specs/features/*.feature`,
  las aserciones ni los umbrales para poner algo en verde.
- **Ningún job de CI ni receta de `just check` llama a Gemini** ni a otro LLM. El juez de `evals/` es una corrida manual.
- **Una cifra dice sobre qué se midió:** commit, fecha y máquina. Las de `docs/entregable-*` son de la entrega y no se actualizan.
- **PostgreSQL de pruebas aislado:** otro proyecto de Compose, con volumen propio y sin puerto en el host. El `docker-compose.yml` fija
  `name: siembra-futuro`, el mismo del original: sin `-p` se usaría la base de datos local de Juan.
- npm con `package-lock.json` (no pnpm): ya es reproducible y `STANDARD.md` §4 admite ese lockfile.
- Una historia = una rama `sf-NN-<tema>` = un PR. SF-01 es la excepción: crea `main`.
- README, commits y código nuevo en inglés; historias, ADRs y documentación interna en español. No se renombran identificadores existentes.
- Lectura permitida fuera del repo: `../ci-standard/` y `../project-template/`; `../keycloak-e2e/` solo `justfile`, `scripts/tool.sh`,
  `tools/` y `.github/workflows/ci.yml`, como ejemplo de `infra.yml`.

## Terminado significa

`just check` en verde en local, CI en verde con `ci-standard@v1`, y un PR que dice qué cambió, qué no cambió, cómo se validó (comando y
resultado tal cual) y qué queda pendiente. Si una casilla no se cumple, se deja abierta con una nota.
