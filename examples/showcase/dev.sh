#!/bin/sh
# gamut showcase — copy the library's static tree into the app before serving.
#
# lustre_dev_tools 2.x serves static files from the project's assets/
# directory (verified in its source: lustre_dev_tools/dev/server.gleam calls
# wisp.serve_static(request, under: "/", from: project.assets)), so the
# library's gamut.css, gamut-scales.css, fonts/, and brands/ presets are
# copied there, together with this app's own static/ files (showcase.css,
# avatar.svg).
#
# Run from examples/showcase (or anywhere — it cds to its own directory):
#
#     ./dev.sh
#     gleam run -m lustre/dev start
set -e
cd "$(dirname "$0")"

rm -rf assets
mkdir -p assets
cp -R ../../priv/static/. assets/
cp -R static/. assets/

echo "assets ready: gamut.css, gamut-scales.css, fonts/, brands/, showcase.css, avatar.svg"
