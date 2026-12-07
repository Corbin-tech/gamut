#!/bin/sh
# Run every CI check, in CI order. Prints one line for each check that
# passes, and the full output only for a check that fails.
# CI (.github/workflows/ci.yml) runs this script, so local and CI agree.
#
# Run from the repo root:  tools/ci.sh
set -u
cd "$(dirname "$0")/.."

log=$(mktemp)
trap 'rm -f "$log"' EXIT
failed=0

step() {
  name=$1
  shift
  if "$@" >"$log" 2>&1; then
    echo "ok    $name"
  else
    echo "FAIL  $name"
    cat "$log"
    failed=1
  fi
}

# Generated files must match their generators.
generated_in_sync() {
  node tools/gen-scales.mjs && node tools/gen-icons.mjs &&
    git diff --exit-code -- priv/static src/gamut/ui/icons
}

step "format" gleam format --check src test
step "build erlang" gleam build
step "build javascript" gleam build --target javascript
step "test erlang" gleam test
step "test javascript" gleam test --target javascript
step "generated files in sync" generated_in_sync
step "icon grammar" node tools/gen-icons.mjs --check
step "design gates" node tools/check-design.mjs
step "docs build" gleam docs build
step "showcase build" sh -c "cd examples/showcase && gleam build"

exit $failed
