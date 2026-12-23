# CAL-09 — Integración continua en GitHub Actions

| Campo | Valor |
|---|---|
| Estado | ✅ Hecho |
| Prioridad | SHOULD |
| Responsable | Juan David Carranza |
| Trazabilidad | ADR-009 |
| Depende de | B-01, IMP-01 |

## Descripción
Pipeline en cada push a `entregable-2`. Se cumplió después de la entrega (SF-04): corre en cada PR y en cada push a `main`.

## Criterios de aceptación
- [x] Jobs: lint, typecheck, `lint:arch`, unit, integración (servicio postgres+pgvector), BDD
- [x] Insignia de estado en el README

## Tareas
- [x] `.github/workflows/ci.yml`

## Evidencia
- Prompt / herramienta IA: Claude Code (Claude Opus 5.6), historia SF-04 de `docs/historias/tanda-01.md`. El workflow llama a `infra.yml@v1` de `ci-standard`; `typecheck` es el job `types`, `lint:arch` corre en `lint`, y unitarias, integración y BDD en `test`.
- Revisión humana: Juan David Carranza, 2026-12-22. Revisó el PR 3, el run en verde y el run que frena.
- Commits / PR: [PR 3](https://github.com/jdcarranzas/siembra-futuro/pull/3). [Run en verde](https://github.com/jdcarranzas/siembra-futuro/actions/runs/51219672046): 299 pruebas (243 + 35 + 21). [Run que frena](https://github.com/jdcarranzas/siembra-futuro/actions/runs/51219727730): un import de `infrastructure` en `domain` hace fallar `lint`.
