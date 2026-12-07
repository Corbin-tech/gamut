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
    node tools/gen-tokens.mjs && node tools/gen-bundle.mjs &&
    gleam run -m gamut/brand -- tidewater 195 >priv/static/brands/tidewater.css &&
    gleam run -m gamut/brand -- flare 350 >priv/static/brands/flare.css &&
    git diff --exit-code -- priv/static src/gamut
}

# The version lives in three places. They must agree before a release.
versions_agree() {
  toml=$(sed -n 's/^version = "\(.*\)"$/\1/p' gleam.toml)
  gleam_const=$(sed -n 's/^pub const version = "\(.*\)"$/\1/p' src/gamut.gleam)
  css=$(sed -n 's/^ \* gamut v\([^ ]*\) .*/\1/p' priv/static/gamut.css)
  echo "gleam.toml=$toml src/gamut.gleam=$gleam_const gamut.css=$css"
  [ -n "$toml" ] && [ "$toml" = "$gleam_const" ] && [ "$toml" = "$css" ]
}

# The showcase head inlines gamut/theme's restore_script; keep them equal.
restore_script_in_sync() {
  lib=$(grep -o 'try{.*catch(e){}' src/gamut/theme.gleam | sed 's/\\"/"/g')
  page=$(grep -o 'try{.*catch(e){}' examples/showcase/gleam.toml)
  [ -n "$lib" ] && [ "$lib" = "$page" ]
}

step "versions agree" versions_agree
step "restore script in sync" restore_script_in_sync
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
