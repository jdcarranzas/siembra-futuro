# Procedencia de este repositorio

Siembra Futuro nació como proyecto de curso de tres personas. Este repositorio es una importación de ese trabajo, hecha el 2026-12-22.
Los otros dos integrantes aparecen como **Compañero 1** y **Compañero 2**, también como autores de sus commits.

## De dónde sale

- Rama `entregable-3` del repositorio del equipo, en su commit `8cfe2be` (hash del original: no existe aquí).
- Se importaron sus 55 commits, con fechas, orden y autoría: 30 de Juan (`jdcarranzas`), 15 de Compañero 1 y 10 de Compañero 2.
- El tag `v1.0.0` marca el mismo punto que en el original: la versión del Entregable 3.
- Lo posterior a esos 55 commits es de este repositorio: la adopción del estándar (`docs/historias/`).

## Qué se quitó de todo el historial

- Los PDF de `docs/`: tenían portadas con nombres, y uno era el enunciado del curso. El texto de los informes sigue en Markdown.
- Los guiones personales de la sustentación (`docs/presentacion/guion-*.md`).

Un commit que solo tocaba esos archivos se conserva vacío, para que la cuenta y las fechas no cambien. Por eso algunos mensajes nombran
archivos que ya no están.

## Qué se reemplazó

- Nombres, correos y cuentas de los otros dos integrantes, en archivos, nombres de archivo, mensajes de commit y autoría. Los correos de
  autoría `companero-1@example.invalid` y `companero-2@example.invalid` son ficticios.
- Correos personales y una ruta de usuario local que aparecían en archivos.
- La dirección del repositorio, que ahora es la de este.

`data/` no cambió: sus nombres son de municipios, colegios y normas.

## Los hashes cambiaron

Reescribir la historia cambia el hash de cada commit. Los que citan los documentos y las evals (11 archivos) se actualizaron al historial
nuevo en un commit propio. Un hash citado dentro de un **mensaje** de commit lo actualizó la misma herramienta que reescribió el historial.

El dato más sensible es `commitBase` de `evals/golden-dataset.json`, porque las evals parten de ese commit. Se comprobó corriendo los casos
C-01, C-08, C-12 y C-22: dan FAIL, PASS, PASS y PASS, igual que el reporte versionado.
