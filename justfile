# One command for what CI checks (STANDARD.md §3, stages 1-6). Node runs in a container (stage `check` of the Dockerfile), so
# Windows (Git Bash) and Linux run the same thing. Needs: bash, git, docker, just.

set shell := ["bash", "-euo", "pipefail", "-c"]
set windows-shell := ["bash", "-euo", "pipefail", "-c"]
set dotenv-load := false

node := "bash scripts/tool.sh"
gitleaks := "zricethezav/gitleaks:v8.30.1@sha256:c00b6bd0aeb3071cbcb79009cb16a60dd9e0a7c60e2be9ab65d25e6bc8abbb7f"
standard := ".cache/ci-standard"

default:
    @just --list

# Stages 1-6, the same as CI.
check: hygiene format lint types test regression

# Build the tools image: Node, git and node_modules (cached after the first time).
tools:
    docker build -q --target check -t siembra-futuro-check:local . >/dev/null

# 1. Secrets in the whole history, plus the scripts of ci-standard@v1: files over 5 MB, README sections.
hygiene: tools
    IMAGE={{gitleaks}} {{node}} git --redact --no-banner --exit-code 1 /repo
    [ -d {{standard}} ] || git init -q {{standard}}
    git -C {{standard}} fetch -q --depth 1 https://github.com/jdcarranzas/ci-standard refs/tags/v1
    git -C {{standard}} checkout -q FETCH_HEAD
    {{node}} python3 {{standard}}/scripts/check_large_files.py .
    {{node}} python3 {{standard}}/scripts/check_readme.py .
    test -f .gitignore

# 2. Formatting without changes (`just fmt` applies it).
format: tools
    {{node}} npx prettier --check .

# Apply the formatter.
fmt: tools
    {{node}} npx prettier --write --log-level warn .

# 3. ESLint, layer boundaries, OpenAPI in sync with the contracts, UI rules, agent skills (their copies are not versioned).
lint: tools
    {{node}} npm run -s lint
    {{node}} npm run -s lint:arch
    {{node}} npm run -s openapi:check
    {{node}} npm run -s ui:audit
    {{node}} npm run -s skills:sync >/dev/null
    {{node}} npm run -s skills:check

# 4. TypeScript.
types: tools
    {{node}} npm run -s typecheck

# 5. Unit tests with coverage, then integration and BDD on a throwaway PostgreSQL. One JUnit per suite in reports/.
test: tools
    bash scripts/test.sh

# 6. Mutation testing of the last commit (uncommitted changes are not tested), and metrics.extra.json for the portfolio.
regression: tools
    mkdir -p reports
    {{node}} node --test scripts/metrics-extra.test.mjs
    {{node}} npm run -s evals:mutacion -- --salida reports/mutation.json
    {{node}} npm run -s test:coverage -- --coverage.reporter=json-summary
    {{node}} node scripts/metrics-extra.mjs
