import assert from 'node:assert/strict';
import test from 'node:test';
import { buildExtra } from './metrics-extra.mjs';

test('missing reports are left out, never written as 0', () => {
  assert.deepEqual(buildExtra({}), {});
  assert.deepEqual(buildExtra({ mutation: { resumen: { total: 0, detectadas: 0 } } }), {});
});

test('a measured 0 is kept and rates go from 0 to 1', () => {
  const result = buildExtra({
    mutation: { resumen: { total: 36, detectadas: 27 } },
    coverage: { total: { lines: { total: 200, covered: 199 } } },
    calibration: {
      fecha: '2026-12-13T04:30:36.294Z',
      humanoVsGraders: { veredictos: { juezLlm: { total: 12, kappa: 0 } } },
    },
  });
  assert.deepEqual(
    result.evals.map(({ name, value }) => [name, value]),
    [
      ['mutation_rate', 0.75],
      ['llm_judge_kappa', 0],
    ],
  );
  assert.match(result.evals[1].dataset, /manual run, 2026-12-13/);
  assert.equal(result.extra.line_coverage, 0.995);
});
