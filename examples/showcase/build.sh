#!/bin/sh
# Build the showcase as a static site in dist/, for any base path.
#
# lustre_dev_tools writes root-absolute URLs (/gamut.css, /showcase.js).
# GitHub Pages serves a project site under /<repo>/, so make every URL in
# index.html relative. The app itself only uses relative URLs.
#
#     ./build.sh        then serve dist/ from any path
set -e
cd "$(dirname "$0")"

./dev.sh >/dev/null
gleam run -m lustre/dev build --minify
sed -i.bak -e 's|href="/|href="./|g' -e 's|src="/|src="./|g' dist/index.html
rm dist/index.html.bak
echo "dist/ ready"
