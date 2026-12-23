# Tanda 01 · Siembra Futuro adopta el estándar (perfil service)

**Estado:** SF-01 a SF-04 cerradas (2026-12-22); SF-05, agregada después, en revisión. El repo sigue privado: pasarlo a público lo decide Juan (D6).

**Objetivo de la tanda:** al cerrarla existe `jdcarranzas/siembra-futuro`, con el historial del proyecto sin nombres de terceros, README en
inglés, `just check`, y el `ci.yml` corto que llama a `infra.yml@v1` con `profile: service`, pasa los 10 gates, publica la imagen en GHCR y
genera un `portfolio-metrics.json` válido. La aplicación no cambia de comportamiento.

Orden obligatorio: SF-01 → SF-02 → SF-03 → SF-04.

## Línea base

Medida el 2026-12-22 sobre `8cfe2be` (rama `entregable-3` del original), en Linux con Node 22.24. El proyecto pide Node ≥ 24.

| Chequeo | Resultado |
|---|---|
| `typecheck`, `lint`, `lint:arch`, `openapi:check`, `skills:check`, `ui:audit` | en verde; 0 violaciones en 101 módulos |
| Tests unitarios | 243 en 29 archivos; mínimo de 80 % por archivo |
| Mutación (`evals:mutacion`) | 36 de 36, en unos 75 s |
| `prettier --check .` | 41 archivos por formatear; 17 si se excluyen Markdown y evidencia de `evals/` |
| gitleaks 8.30.1 en todo el historial | sin hallazgos |
| `npm audit` | 6 avisos moderados, 0 altos y 0 críticos |
| Archivos > 5 MB | 0 |
| **Sin medir** (no había Docker) | integración (35 según el README), BDD (21 escenarios), imagen y Trivy |

Ya existen: `/api/v1/health`, `/api/v1/ready`, OpenAPI generado, ADR-001 a ADR-009, Dockerfile multi-stage con usuario no root.

## Decisiones (2026-12-22)

- **D1 · Repo nuevo, historial reescrito.** Se conservan los 55 commits con sus fechas, y a quién pertenece cada uno, sin nombres. Un repo sin
  historial rompería las evals, que parten de un commit del propio repo (`commitBase` del golden dataset).
- **D2 · Sin nombres de terceros (decidido por Juan).** Son *Compañero 1* y *Compañero 2*, también como autores de sus commits. No se
  enlaza el repo original.
- **D3 · `infra.yml`, no `node.yml` (decidido por Juan).** Los gates de código son recetas del `justfile`; `ci-standard` no cambia. Costo:
  la cobertura va en `extra`, porque `infra.yml` no llena `quality.coverage`.
- **D4 · Fuera de todo el historial:** los PDF (portadas con nombres y el enunciado del curso) y los guiones personales de la sustentación. El
  informe queda en Markdown.
- **D5 · Sin `LICENSE`.** No se puede licenciar código de otros sin su acuerdo; el README lo dice.
- **D6 · El repo nace privado.** Pasarlo a público, y con él la imagen de GHCR, lo decide y lo hace Juan al cerrar la tanda.
- **D7 · npm y nombres en español se quedan.** Cambiar a pnpm o traducir identificadores no aporta a esta tanda.

---

## SF-01 · Repo propio con el historial limpio

**Como** dueño del portafolio, **quiero** un repo mío que conserve la historia del proyecto sin exponer a nadie, **para** mostrar cómo se
construyó.

**Criterios de aceptación**
- [x] `uv run --no-project .privado/reescribir_historial.py` termina con `0 nombres, correos o cuentas de terceros en 55 commits` e
      `Importados 55 de 55 commits`. El guion ya se probó en una copia. Si falla, **se para y se reporta**; no se importa a mano.
- [x] `git log --format='%an' | sort | uniq -c` da 30 commits de `jdcarranzas`, 15 de Compañero 1 y 10 de Compañero 2.
- [x] `git status --ignored` muestra `.privado/` como ignorada **antes** del primer commit. Se ignora por `.git/info/exclude`: así ni siquiera
      `.gitignore` la nombra.
- [x] El guion deja sin commit los hashes citados, actualizados al historial nuevo (11 archivos). Van en un commit propio:
      `docs: update cited commit hashes after the history rewrite`.
- [x] Después, otro commit con `CLAUDE.md` y `docs/historias/`.
- [x] `docs/PROCEDENCIA.md`: de dónde sale (rama y commit `8cfe2be`), qué se quitó (D4), qué se reemplazó y que los hashes cambiaron. Sin
      nombres, cuentas ni enlace al original.
- [x] `npm ci`, `npm test` y `npm run evals:mutacion` dan 243 y 36 de 36, como en la línea base.
- [x] `npm run evals:determinista -- --casos C-01,C-08,C-12,C-22` da FAIL, PASS, PASS y PASS, igual que el reporte versionado: prueba que
      `commitBase` apunta bien.
- [x] Repo **privado** `jdcarranzas/siembra-futuro` creado con `gh`; se sube `main` y el tag `v1.0.0`, después de `--verificar`.

**Evidencia (2026-12-22, Windows 11, Node 26.13.1, sobre `ed5c692`):**
- Guion: `0 nombres, correos o cuentas de terceros en 55 commits` e `Importados 55 de 55 commits en main; hashes citados actualizados en 11
  archivos`. Una segunda corrida en otra carpeta dio el mismo `HEAD` y los mismos 11 archivos.
- Autores: 30 `jdcarranzas`, 15 Compañero 1, 10 Compañero 2. `git status --ignored` mostró `!! .privado/` antes del primer commit.
- `npm test`: 243 en 29 archivos. `npm run evals:mutacion`: 36/36. `evals:determinista` de los cuatro casos: C-01 FAIL (mutación), C-08 PASS,
  C-12 PASS, C-22 PASS.
- Repo privado creado; `main` y `v1.0.0` subidos después de `--verificar` (0 nombres en 58 commits).

**Fuera de alcance:** cambiar código, borrar o mover el original. **Depende de:** —.

---

## SF-02 · Higiene, formato y README en inglés

**Como** visitante, **quiero** entender en un minuto qué es, quién hizo qué y cómo correrlo, **para** confiar en lo que veo.

**Criterios de aceptación**
- [x] `README.md` en inglés con las secciones **What it is · Why · How to run · How it's tested · Project status**; pasa
      `check_readme.py` de `ci-standard`. El actual se conserva en `docs/README.es.md` con sus enlaces corregidos.
- [x] Sección *My role*: proyecto de curso de tres personas. Juan: arquitectura (ADR-003 a ADR-009 y C4), núcleo determinista, capa RAG,
      skills de seguridad y de calidad de pruebas, y mutación. Lo que lideró cada compañero se dice sin nombrarlo.
- [x] El README cuenta de frente: el código se generó con IA bajo specs y revisión humana, con enlace a `skills/revision-humana.md`; y el juez
      LLM tuvo kappa 0 frente a un solo calificador, así que **no está validado**.
- [x] *Project status* dice lo que falta: **no hay circuit breaker** (IMP-05 y CAL-08 siguen pendientes; `BREAKER_TIMEOUT_MS` se lee pero
      nadie lo usa), no hay límite de peticiones y los datos educativos cubren tres municipios. Lo que sí hay es degradación a la cita oficial
      cuando Gemini falla.
- [x] Nada fuera de `docs/PROCEDENCIA.md` presenta el circuit breaker como implementado (README, diagramas y ADR-006 se revisan; un ADR
      aceptado no se reescribe, se le agrega una nota).
- [x] Enlaces relativos: 0 rotos. Hoy varios apuntan a los PDF y guiones que ya no están (D4). `.gitignore` excluye los PDF generados.
- [x] `.prettierignore` agrega Markdown y la evidencia de `evals/` (`reportes/`, `casos/`, `calibracion/`, `golden-dataset.json`): reformatear
      evidencia no aporta y ensucia la comparación.
- [x] `prettier --write` en **un solo commit mecánico**, con su SHA en `.git-blame-ignore-revs`. Después, 243 tests y 36 de 36 mutantes: las
      mutaciones buscan texto exacto en `src/`, así que un cambio de formato puede romperlas.
- [x] El PR se fusiona **sin squash**, para que el SHA del commit de formato siga existiendo.

**Evidencia (2026-12-22, Windows 11, Node 26.13.1):**
- `check_readme.py`: `all mandatory sections present`. Enlaces relativos en Markdown y HTML: 250 revisados, 0 rotos.
- Circuit breaker: nota de estado en ADR-005 a ADR-008 y en la tabla comparativa; `requerimientos/arquitectura.md` y los tres diagramas C4
  (con su PNG) dicen que está planeado. SDD, `.feature` y RTM no cambian: son la especificación, y la RTM ya decía `PENDIENTE`.
- Formato: 17 archivos en `4bbd9ef`. Después, 243 pruebas y 36/36 mutantes. Prettier separó un `@ts-expect-error` de su línea en
  `graders.test.ts` y `typecheck` falló; se corrigió en un commit aparte, sin tocar aserciones.

**Fuera de alcance:** traducir `docs/`, corregir los avisos de `npm audit`, implementar el circuit breaker. **Depende de:** SF-01.

---

## SF-03 · `justfile`, imágenes fijas y pruebas contra PostgreSQL

**Como** desarrollador, **quiero** un comando que corra lo mismo que el CI, **para** saber antes del push si algo se rompe.

**Criterios de aceptación**
- [x] `just check` = `hygiene format lint types test regression`, igual en Windows (Git Bash) y Linux. Solo pide `bash`, `git`, `docker` y
      `just`: Node corre en un contenedor, porque `infra.yml` no instala Node y el proyecto exige ≥ 24.
- [x] Imagen de herramientas propia (Node 24 con git, que la mutación necesita). `node_modules` en un volumen con nombre: los binarios de Windows
      no sirven en Linux y no se toca la carpeta del host.
- [x] Node 24 y `pgvector/pgvector:pg16` fijados por **digest** en Dockerfile, Compose e imagen de herramientas; una versión se escribe en un
      solo lugar o un chequeo falla si difieren.
- [x] Recetas:

      | Receta | Corre |
      |---|---|
      | `hygiene` | gitleaks en todo el historial y los scripts de `ci-standard@v1` |
      | `format` | `prettier --check .` |
      | `lint` | ESLint, `lint:arch`, `openapi:check`, `ui:audit` y `skills:sync` seguido de `skills:check` (las copias no se versionan) |
      | `types` | `typecheck` (genera antes los tipos de Next.js si hacen falta en un clon limpio) |
      | `test` | unitarias con cobertura, integración y BDD; un JUnit por suite en `reports/` |
      | `regression` | mutación y `metrics.extra.json` |

- [x] PostgreSQL de pruebas en un proyecto de Compose propio (`-p siembra-futuro-check`), con volumen propio, sin puerto en el host, y apagado
      siempre, falle o no. Se comprueba que un `siembra-futuro` ya levantado en la misma máquina no cambia.
- [x] `test` da 243 unitarias, 35 de integración y 21 escenarios. Si integración o BDD difieren de lo que dice el README, se diagnostica y se
      reporta; no se ajusta la prueba.
- [x] `metrics.extra.json` (ignorado por git), solo con `evals` y `extra`:
  - de este run: tasa de mutación y cobertura de líneas (0 a 1). La cobertura se mide dentro de `regression`: en CI los jobs no comparten disco;
  - de reportes versionados, con `dataset` que diga que son una corrida manual y su fecha: grader determinista y kappa del juez;
  - lo que falte se omite, nunca se escribe como 0.
- [x] `just check` no deja archivos versionados modificados. Hoy `evals:mutacion` reescribe `evals/reportes/mutacion-repo.json`.
- [x] Ninguna variable `GEMINI_*` llega a los contenedores, y se verifica en la receta.
- [x] Imagen de la app: `docker build` sin argumentos da la etapa `runner`; Trivy local con 0 críticas corregibles, o el PR las lista con su
      plan. Una excepción en `.trivyignore` lleva `exp:AAAA-MM-DD` y la aprueba Juan.

**Evidencia (2026-12-22, Windows 11 con Docker Desktop; Linux: contenedor Alpine, usuario 1001, clon limpio con `--depth 1`):**
- `just check` en Windows: exit 0 en 114 s, sin archivos versionados modificados. En Linux, las seis recetas dan exit 0. La primera corrida en
  Linux falló: el volumen de `node_modules` lo había usado `root` y Vite no podía escribir su caché. Ahora hay un volumen por usuario.
- `test`: 243 unitarias, 35 de integración y 21 escenarios (96 pasos), igual que el README. `regression`: 36/36 y 99,66 % de líneas.
- Versiones: Node en el `ARG` del `Dockerfile` (la imagen de herramientas es su etapa `check`) y PostgreSQL en `docker-compose.yml`, que
  `docker-compose.check.yml` solo complementa.
- `siembra-futuro` estaba levantado: mismos contenedores y hora de arranque, volcado idéntico antes y después, y 0 filas escritas. Con una suite
  que falla a propósito, no quedan contenedor ni volumen de prueba.
- Gemini: con `GEMINI_API_KEY` definida en el host, `just check` pasa; si se fuerza su entrada al contenedor, `tool.sh` termina con exit 1.
- Trivy 0.70.0 sobre la etapa `runner`: 0 críticas y 25 altas corregibles, todas de la imagen base (22 de `tar`, dentro de npm; 3 de busybox).
  No frenan `scan`; se corrigen al subir el digest de Node. Sin `.trivyignore`.
- La mutación prueba el último commit, no los cambios sin confirmar: así funcionaba ya y queda dicho en el `justfile`.

**Fuera de alcance:** `test:security` y `test:load` (necesitan la app levantada), `evals:determinista` completo (necesita el historial, y el CI
clona solo el último commit). **Depende de:** SF-02.

---

## SF-04 · CI con `ci-standard@v1`

**Como** dueño del portafolio, **quiero** el mismo pipeline que los otros repos, **para** que la página lea sus métricas igual.

**Criterios de aceptación**
- [x] `.github/workflows/ci.yml` corto (`STANDARD.md` §3): `infra.yml@v1`, `profile: service`, `junit-files` con los tres reportes de SF-03 y
      `permissions: { contents: read, packages: write }`.
- [x] El run del PR pasa los gates 1–8 y `metrics`. El PR trae el enlace y el tiempo por job.
- [x] `portfolio-metrics` es válido y trae `image`, `evals`, `extra` y `quality.tests` = 299 (243 + 35 + 21), o el número real explicado.
- [x] El gate frena de verdad: en una rama desechable, un import prohibido de `infrastructure` en `domain` hace fallar `lint`. Se enlaza el run y
      la rama se borra.
- [x] Tras fusionar, `publish` sube `ghcr.io/jdcarranzas/siembra-futuro` con tag por SHA. La imagen descargada responde 200 en
      `/api/v1/health` y en `/api/v1/ready` con la base sembrada, en modo `extractivo`, en un proyecto de Compose aislado.
- [x] `requerimientos/04-calidad/CAL-09-ci.md` queda en ✅ con la evidencia, también en el tablero.
- [x] Si hizo falta cambiar `ci-standard`, **se para y se propone**: ese cambio va en otra sesión y otro repo.

**Evidencia (2026-12-22):**
- [Run del PR](https://github.com/jdcarranzas/siembra-futuro/actions/runs/51219672046), sobre `d14045f`: en verde en 19 min 34 s. Por job: hygiene 8 s, format 92 s, lint 115 s, types 95 s,
  test 138 s, regression 450 s, build 149 s, scan 42 s, metrics 15 s. Cada job de código reconstruye la imagen de herramientas.
- `portfolio-metrics`: `quality.tests` = 299, `image` de 71,3 MB, cuatro `evals` y `extra.line_coverage` = 0,9966.
- [Run que frena](https://github.com/jdcarranzas/siembra-futuro/actions/runs/51219727730): `error dominio-puro: …/catalogo-tramites.ts → src/shared/infrastructure/db.ts`. `lint` falla y no
  corren `types`, `test`, `regression`, `build` ni `scan`. PR 4 cerrado y rama borrada.
- `ci-standard` no cambió.
- [Run de `main`](https://github.com/jdcarranzas/siembra-futuro/actions/runs/51226335446), sobre `7285bf9`: los 10 jobs en verde, `publish` en 17 s. La imagen descargada
  (`sha256:4cdd1bc3…`) da 200 en `/health` y en `/ready` (`baseDatos` y `pgvector` en ok) con la base sembrada, en modo `extractivo`, sin
  variables `GEMINI_*` y en el proyecto de Compose `siembra-futuro-image-check`, que ya se borró. Esta casilla va en un PR aparte porque la
  evidencia no existe antes de fusionar.

**Depende de:** SF-03.

---

## SF-05 · Imagen final sin npm

**Como** responsable de la imagen, **quiero** quitar de la etapa `runner` lo que la app no usa, **para** no publicar vulnerabilidades ajenas.

**Criterios de aceptación**
- [x] La etapa `runner` no tiene `npm`, `npx` ni `corepack`; la app arranca con `node server.js`.
- [x] Trivy antes y después, con 0 críticas.
- [x] `/api/v1/health` y `/api/v1/ready` dan 200 con la imagen nueva, en un proyecto de Compose aislado.
- [x] `just check` en verde.
- [x] CI en verde.

**Evidencia (2026-12-22, Windows 11 con Docker Desktop):**
- Trivy 0.70.0, vulnerabilidades corregibles de la imagen final:

  | | Críticas | Altas | Medias | Bajas |
  |---|---|---|---|---|
  | Antes | 0 | 25 | 12 | 3 |
  | Después | 0 | 3 | 6 | 3 |

  Salen las 22 altas de `tar`, que venía dentro de npm. Las 12 que quedan son de busybox (`busybox`, `busybox-binsh` y `ssl_client`), de la
  imagen base.
- Proyecto `siembra-futuro-sf05`, con la base sembrada y en modo `extractivo`: `/health` 200 y `/ready` 200 (`baseDatos` y `pgvector` en ok).
  El proyecto ya se borró.
- `just check`: exit 0 en 144 s; 243 + 35 + 21 pruebas y 36/36 mutantes.
- CI: [run del PR 6](https://github.com/jdcarranzas/siembra-futuro/actions/runs/51240861479) en verde, con `scan` incluido; `publish` solo corre en `main`.
- El tamaño no baja (296,7 MB sin comprimir): los archivos se borran en una capa nueva y siguen en la capa de la imagen base.

**Fuera de alcance:** yarn, que también viene en la imagen base y sigue ahí (Trivy no le reporta nada), y busybox. **Depende de:** SF-04.

---

## Al cerrar la tanda

- Resumen en el PR de SF-04: gates, tiempo por job, tests por suite, métricas publicadas y hallazgos.
- Revisión previa a publicar: `--verificar` con 0 nombres; gitleaks sin hallazgos; títulos y cuerpos de PR y nombres de rama sin nombres. **Se
  para ahí:** Juan decide si pasa a público (D6).
  - Hecha el 2026-12-22 sobre `7285bf9`: 0 nombres en 78 commits; gitleaks sin hallazgos en todo el historial; 0 nombres en títulos y cuerpos
    de PR, ramas y logs de los cuatro runs de CI. Las 21 versiones de las capturas, revisadas a ojo, solo muestran alias de prueba.
- No se escribe la tanda 02 sin hablarlo. Candidatas: `test:security` en un workflow aparte, circuit breaker (IMP-05 y CAL-08), límite de
  peticiones y demo pública en modo extractivo.
