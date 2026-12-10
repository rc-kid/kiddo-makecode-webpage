#!/usr/bin/env bash
# Builds the kidDo MakeCode Arcade editor as a static, minified web site in ./static-site (not in git), for
# publish-static-site.sh.
#
#   ./build-static-site.sh           about 6 minutes; logs in ./build-logs
#
# The sources are clones of rc-kid's pxt, pxt-arcade and pxt-common-packages forks next to this repo (or in
# $KIDDO_ARCADE), used as checked out. For the site that's the static-only branches: pxt `staticpkg-fixes` (on top of
# game-from-device) and pxt-arcade `kiddo-static` (on top of kiddo-codal: kidDo branding, our own telemetry instead of
# Microsoft's, the Baloo 2 font). A full pxt build (staticpkg needs the side apps too), then `pxt staticpkg --minify` in
# pxt-arcade, then the fixes staticpkg doesn't do yet:
#
# - the simulator: pxt-arcade has no simulator source, so there is no simulator.html; the pages use Microsoft's
#   hosted one, as `pxt serve` does;
# - /static: the editor asks for /static/..., which staticpkg puts under docs/static (a link here; the Pages upload
#   copies the files behind links).
#
# kidDo's native image must be in pxt-arcade/built/hexcache first (run-kiddo-arcade.sh --build in the workspace puts
# it there), or kidDo games can't be downloaded from the site. To try the result locally:
#   python3 -m http.server -d static-site 3253
#
# The output must stay outside pxt-arcade/built: staticpkg copies every .js/.json under built/, so an older package
# there would be swallowed into the new one.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
WS="${KIDDO_ARCADE:-$(dirname "$HERE")}"
SITE="$HERE/static-site"
LOGS="$HERE/build-logs"
for r in pxt pxt-arcade pxt-common-packages; do
    [ -d "$WS/$r/.git" ] || { echo "!! no $r clone in $WS (set KIDDO_ARCADE to the folder with the clones)" >&2; exit 1; }
done
mkdir -p "$LOGS"
source ~/.nvm/nvm.sh >/dev/null && nvm use 24 >/dev/null

echo ">> pxt-arcade: $(git -C "$WS/pxt-arcade" branch --show-current)"
echo ">> building pxt ($(git -C "$WS/pxt" branch --show-current)), log in $LOGS/pxt-gulp.log"
cd "$WS/pxt"
npx gulp > "$LOGS/pxt-gulp.log" 2>&1

echo ">> packaging the site (pxt staticpkg --minify), log in $LOGS/staticpkg.log"
cd "$WS/pxt-arcade"
rm -rf built/packaged built/packaged-min
# PXT_FORCE_LOCAL: staticpkg runs buildtarget, which must build the C++ locally (see run-kiddo-arcade.sh)
PXT_FORCE_LOCAL=1 PXT_NODOCKER=1 CMAKE_POLICY_VERSION_MINIMUM=3.5 GIT_TERMINAL_PROMPT=0 \
    pxt staticpkg --minify --output "$SITE" > "$LOGS/staticpkg.log" 2>&1
# the build regenerates shims.d.ts files: restore only those (other uncommitted work in libs/ stays)
git ls-files -m -- 'libs/*shims.d.ts' | xargs -r git checkout --
rm -f libs/screen---kiddo/shims.d.ts

echo ">> fixing up the site"
cd "$SITE"
for f in *.html *.js; do
    [ -f "$f" ] || continue
    if grep -q '"simUrl": "/simulator.html"' "$f"; then
        sed -i 's#"simUrl": "/simulator.html"#"simUrl": "https://trg-arcade.userpxt.io/---simulator"#' "$f"
        echo "   simulator URL in $f"
    fi
done
[ -e static ] || ln -s docs/static static

echo ">> done: $SITE, $(du -sh --exclude=docs . | cut -f1) without docs, $(ls hexcache | wc -l) native images"
