#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${PROJECT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"

run_timed() {
  local label="$1"
  shift
  printf '[timing] %s\n' "$label" >&2
  /usr/bin/time -p "$@"
}

run_timed 'npm install' npm install

build_needed=false
if [[ ! -f dist/index.html ]]; then
  build_needed=true
else
  shopt -s globstar nullglob
  for input in index.html package.json package-lock.json vite.config.* src/**/*; do
    if [[ -f "$input" && "$input" -nt dist/index.html ]]; then
      build_needed=true
      break
    fi
  done
fi

if [[ "$build_needed" == true ]]; then
  run_timed 'npm run build' npm run build
fi

static_dir="$PROJECT_DIR/dist"
run_timed 'create deployment metadata directory' mkdir -p /home/runner/work/_temp/omgithub-web
run_timed 'write deployment metadata' node -e '
  const fs = require("node:fs");
  const path = "/home/runner/work/_temp/omgithub-web/deployment-output.json";
  const value = { project: process.argv[1], directory: process.argv[2] };
  fs.writeFileSync(path, `${JSON.stringify(value)}\\n`);
' "$PROJECT_DIR" "$static_dir"

if [[ ! -f "$static_dir/index.html" ]]; then
  printf 'Build output is missing: %s/index.html\n' "$static_dir" >&2
  exit 1
fi

printf 'Serving %s on port %s\n' "$static_dir" "$PORT"
run_timed 'npm run preview' npm run preview -- --port "$PORT" --strictPort
