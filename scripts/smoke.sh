#!/usr/bin/env bash
# Run the installed command in a clean directory without build tools on PATH.
#
# Usage:
#   scripts/smoke.sh <absolute command path>
#
# Example:
#   scripts/smoke.sh "$PWD/bin/spike-rust-python-app"

set -euo pipefail

main() {
  local command_path="${1:?absolute command path required}"
  SMOKE_WORKDIR="$(mktemp -d "${TMPDIR:-/tmp}/spike smoke.XXXXXX")"
  export SMOKE_WORKDIR
  trap cleanup EXIT

  run_application "$command_path" "$SMOKE_WORKDIR"
  check_outputs "$SMOKE_WORKDIR"
  printf 'smoke passed\n'
}

run_application() {
  local command_path="$1"
  local workdir="$2"
  (
    cd "$workdir"
    env -i HOME="${HOME:?HOME must be set}" PATH=/usr/bin:/bin \
      SPIKE_PYTHON="${SPIKE_PYTHON:-python3}" "$command_path" --out .
  )
}

check_outputs() {
  local workdir="$1"
  local expected="$workdir/expected.toml"
  printf 'title = "spike"\nx = [1, 2, 3, 4, 5]\ny = [1, 4, 9, 16, 25]\n' > "$expected"
  cmp "$expected" "$workdir/data.toml"
  file "$workdir/plot.png" | grep -q 'PNG image data'
}

cleanup() {
  rm -rf "$SMOKE_WORKDIR"
}

main "$@"
