#!/usr/bin/env bash
# Stage 5: unit, integration and BDD. PostgreSQL runs in its own Compose project, with its own volume and no host port, and is
# always removed. `-p` matters: docker-compose.yml is named siembra-futuro, like a copy of the app you may have running.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
project=siembra-futuro-check
db() { docker compose -p "$project" -f docker-compose.yml -f docker-compose.check.yml "$@"; }

mkdir -p reports
rm -f reports/junit-*.xml
bash scripts/tool.sh npm run -s test:coverage -- --reporter=default --reporter=junit --outputFile.junit=reports/junit-unit.xml

trap 'db down -v --timeout 2' EXIT
db up -d --wait db
export NETWORK=${project}_default
bash scripts/tool.sh npm run -s test:integration -- --reporter=default --reporter=junit --outputFile.junit=reports/junit-integration.xml
bash scripts/tool.sh npm run -s test:bdd -- --format junit:reports/junit-bdd.xml
