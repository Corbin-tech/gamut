#!/bin/sh
# Run every CI check, in CI order. Prints one line for each check that
# passes, and the full output only for a check that fails.
# CI (.github/workflows/ci.yml) runs this script, so local and CI agree.
#
# Run from the repo root:  tools/ci.sh
set -u
cd "$(dirname "$0")/.."

log=$(mktemp)
trap 'rm -f "$log" "$log".*' EXIT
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

# A checksum of every file the generators can write.
generated_state() {
  {
    find priv/static src/gamut -type f
    echo examples/showcase/src/showcase/icon_index.gleam
  } | LC_ALL=C sort | xargs cksum
}

# Write a brand file only once its generator has succeeded: a failed run
# must not leave the committed file empty.
brand() {
  gleam run -m gamut/brand -- "$1" "$2" >"$log.brand" &&
    mv "$log.brand" "priv/static/brands/$1.css"
}

# Generated files must match their generators: running every generator
# changes nothing. The comparison is with the files as they are now, so
# it holds with staged, unstaged and untracked work alike.
generated_in_sync() {
  generated_state >"$log.before" &&
    node tools/gen-scales.mjs && node tools/gen-icons.mjs &&
    node tools/gen-icon-index.mjs &&
    node tools/gen-tokens.mjs && node tools/gen-bundle.mjs &&
    brand tidewater 195 && brand flare 350 &&
    generated_state >"$log.after" || return 1
  if ! diff "$log.before" "$log.after"; then
    echo "The generators changed the files above (checksum, size, path)."
    echo "Review the result with git diff, and commit it."
    return 1
  fi
}

# Each generated icon module comes from a folder of masters. A module
# whose folder is gone is stale: the generator no longer writes it.
icon_modules_current() {
  for module in src/gamut/ui/icons/*.gleam; do
    icon=$(basename "$module" .gleam)
    case $icon in
    catalog | icon) continue ;;
    esac
    if [ ! -d "icons/src/$icon" ]; then
      echo "$module has no icons/src/$icon: delete it"
      return 1
    fi
  done
  for module in src/gamut/ui/icons/soft/*.gleam; do
    [ -e "$module" ] || continue
    icon=$(basename "$module" .gleam)
    case $icon in
    catalog) continue ;;
    esac
    if [ ! -d "icons/soft/$icon" ]; then
      echo "$module has no icons/soft/$icon: delete it"
      return 1
    fi
  done
}

# The site that Pages deploys: the minified bundle, with every URL in
# index.html relative so it works under /<repo>/.
showcase_bundle() {
  examples/showcase/build.sh || return 1
  if grep -n -E '(href|src)="/' examples/showcase/dist/index.html; then
    echo "index.html has root-absolute URLs"
    return 1
  fi
  [ -s examples/showcase/dist/showcase.js ] && [ -s examples/showcase/dist/gamut.min.css ]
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
step "format" gleam format --check src test examples/showcase/src
step "build erlang" gleam build
step "build javascript" gleam build --target javascript
step "test erlang" gleam test
step "test javascript" gleam test --target javascript
step "generated files in sync" generated_in_sync
step "icon modules current" icon_modules_current
step "icon grammar" node tools/gen-icons.mjs --check
step "design gates" node tools/check-design.mjs
step "docs build" gleam docs build
step "showcase bundle" showcase_bundle
step "browser tests" tools/browser-tests.sh --no-build

exit $failed
