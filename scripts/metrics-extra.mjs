#!/usr/bin/env node
/* eslint-disable no-console -- CLI script: prints what it writes */
/**
 * Writes metrics.extra.json for the portfolio (STANDARD.md §9). Two sources, told apart in `dataset`:
 * what `just regression` measured in this run, and versioned reports of manual runs, with their date.
 * A value that is missing is left out, never written as 0.
 */
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

const isNumber = (value) => typeof value === 'number' && Number.isFinite(value);
const ratio = (part, total) =>
  isNumber(part) && isNumber(total) && total > 0
    ? Math.round((part / total) * 1e4) / 1e4
    : undefined;

export function buildExtra({ mutation, coverage, grader, calibration }) {
  const seeded = calibration?.deteccionDeDefectosSembrados?.porGrader?.determinista;
  const patches = calibration?.aprobacionDeArtefactosGeneradosPorIA?.determinista;
  const judge = calibration?.humanoVsGraders?.veredictos?.juezLlm;
  const graderRun = `versioned report of a manual run, ${grader?.fecha?.slice(0, 10)}`;
  const judgeRun = `versioned report of a manual run, ${calibration?.fecha?.slice(0, 10)}`;
  const evals = [
    {
      name: 'mutation_rate',
      value: ratio(mutation?.resumen?.detectadas, mutation?.resumen?.total),
      dataset: `${mutation?.resumen?.total} mutants of domain, API and security rules; this run`,
    },
    {
      name: 'deterministic_grader_ai_patches_approved',
      value: grader && ratio(patches?.aprobados, patches?.evaluados),
      dataset: `${patches?.evaluados} AI-written patches; ${graderRun}`,
    },
    {
      name: 'deterministic_grader_seeded_defects_detected',
      value: grader && ratio(seeded?.detectados, seeded?.total),
      dataset: `${seeded?.total} patches with a seeded defect; ${graderRun}`,
    },
    {
      name: 'llm_judge_kappa',
      value: judge?.kappa,
      dataset: `${judge?.total} patches against one human grader (judge not validated); ${judgeRun}`,
    },
  ].filter((e) => isNumber(e.value));

  const lines = coverage?.total?.lines;
  const lineCoverage = ratio(lines?.covered, lines?.total);
  const extra = isNumber(lineCoverage)
    ? {
        line_coverage: lineCoverage,
        line_coverage_scope:
          'unit tests over the shared kernel and the domain and application layers; this run',
      }
    : {};
  return {
    ...(evals.length > 0 ? { evals } : {}),
    ...(Object.keys(extra).length > 0 ? { extra } : {}),
  };
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  const read = (path) => (existsSync(path) ? JSON.parse(readFileSync(path, 'utf8')) : undefined);
  const result = buildExtra({
    mutation: read('reports/mutation.json'),
    coverage: read('coverage/coverage-summary.json'),
    grader: read('evals/reportes/determinista-casos.json'),
    calibration: read('evals/reportes/calibracion.json'),
  });
  const text = `${JSON.stringify(result, null, 2)}\n`;
  writeFileSync('metrics.extra.json', text);
  console.log(text);
}
