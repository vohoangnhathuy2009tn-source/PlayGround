#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${PROJECT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
CAPTURE_URL="${CAPTURE_URL:-}"
CAPTURE_DIR="${CAPTURE_DIR:-}"

if [[ -z "$CAPTURE_URL" || -z "$CAPTURE_DIR" ]]; then
  printf 'Set CAPTURE_URL and CAPTURE_DIR.\n' >&2
  exit 1
fi
if [[ "$CAPTURE_URL" != http://* && "$CAPTURE_URL" != https://* ]]; then
  printf 'CAPTURE_URL must be an absolute HTTP(S) URL.\n' >&2
  exit 1
fi
if [[ "$CAPTURE_DIR" != /* ]]; then
  printf 'CAPTURE_DIR must be an absolute path outside the project.\n' >&2
  exit 1
fi
case "$CAPTURE_DIR/" in
  "$PROJECT_DIR/"*)
    printf 'CAPTURE_DIR must be outside the project directory.\n' >&2
    exit 1
    ;;
esac

run_timed() {
  local label="$1"
  shift
  printf '[timing] %s\n' "$label" >&2
  /usr/bin/time -p "$@"
}

cd "$PROJECT_DIR"
run_timed 'create capture directory' mkdir -p "$CAPTURE_DIR"
export CAPTURE_URL CAPTURE_DIR
export CAPTURE_READY_SELECTOR='.screen'
export CAPTURE_STRICT=1
run_timed 'capture desktop and mobile browser views' node "${RUNTIME_DIR:?}/scripts/default-capture.mjs"
