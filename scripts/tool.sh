#!/usr/bin/env bash
# Runs one command in the tools image with the repository mounted at /repo. Works from Git Bash on Windows and on Linux.
# Usage: scripts/tool.sh COMMAND [ARGS...]
#   IMAGE=...    another image, run with its own entrypoint (gitleaks)
#   NETWORK=...  Docker network to join (the test database)
set -euo pipefail
root=$(git rev-parse --show-toplevel)
opts=(--rm -e HOME=/tmp -w /repo)
if command -v cygpath >/dev/null 2>&1; then
  root=$(cygpath -m "$root")
  export MSYS_NO_PATHCONV=1 # otherwise Git Bash rewrites /repo
else
  opts+=(--user "$(id -u):$(id -g)") # reports stay owned by the user
fi
opts+=(-v "$root:/repo")
[ -z "${NETWORK:-}" ] || opts+=(--network "$NETWORK" -e DATABASE_URL=postgres://siembra:siembra@db:5432/siembra)
if [ -n "${IMAGE:-}" ]; then
  exec docker run "${opts[@]}" "$IMAGE" "$@"
fi
# A new volume starts as a copy of the image's node_modules: Linux binaries, and the host's folder stays untouched.
# One volume per user: Vite writes its cache there, and another user could not overwrite it.
# shortcut: every change of the lockfile or the Dockerfile leaves an old volume behind; `docker volume prune -a` removes them.
key=$(cd "$root" && cat package-lock.json Dockerfile | git hash-object --stdin | cut -c1-12)
opts+=(-v "siembra-futuro-check-modules-$(id -u)-$key:/repo/node_modules")
# Single quotes on purpose: expanded inside the container.
# shellcheck disable=SC2016
exec docker run "${opts[@]}" siembra-futuro-check:local sh -c '
  if env | grep -q "^GEMINI_"; then echo "tool.sh: a GEMINI_ variable reached the container" >&2; exit 1; fi
  exec "$@"' sh "$@"
