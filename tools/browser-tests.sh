#!/bin/sh
# Browser tests: drive the built showcase in headless Chrome and check the
# keyboard contract of each APG pattern, focus management, and axe in light
# and dark. Everything the unit tests cannot see: real event handlers,
# effects and FFI.
#
# Run from anywhere:  tools/browser-tests.sh [--no-build] [test files…]
#
# Needs Node 22+ and a Chrome or Chromium: $CHROME_BIN, or one on the PATH.
# Without either, Playwright's own Chromium is downloaded once.
# The tooling lives in tools/browser (its own package.json, pinned), so
# nothing here ships in the Hex package.
set -eu
cd "$(dirname "$0")/browser"

build=1
if [ "${1:-}" = "--no-build" ]; then
  build=0
  shift
fi
[ "$build" = 1 ] && ../../examples/showcase/build.sh

# Install the two pinned dependencies when the lockfile changed.
if ! cmp -s package-lock.json node_modules/.installed-lock 2>/dev/null; then
  npm ci --no-audit --no-fund --loglevel=error
  cp package-lock.json node_modules/.installed-lock
fi

if [ -z "${CHROME_BIN:-}" ]; then
  found=0
  for name in google-chrome google-chrome-stable chromium chromium-browser; do
    command -v "$name" >/dev/null 2>&1 && found=1 && break
  done
  [ "$found" = 1 ] || npx --no-install playwright-core install chromium
fi

if [ "$#" -gt 0 ]; then
  exec node --test --test-concurrency=1 "$@"
fi
exec node --test --test-concurrency=1 tests/*.test.mjs
