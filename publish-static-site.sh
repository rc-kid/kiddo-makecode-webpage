#!/usr/bin/env bash
# Publishes ./static-site (built by ./build-static-site.sh) as a release of this repo, whose workflow
# (.github/workflows/deploy.yml) then deploys it to https://makecode.kid-do.org. Nothing of the site goes into git.
#
#   ./publish-static-site.sh [tag]        tag defaults to editor-YYYYMMDD-HHMM
#
# Needs the GitHub CLI (gh), logged in with rights to create releases in the repo. The release notes record which
# commits of the clones next to this repo (or in $KIDDO_ARCADE) the site was built from.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
WS="${KIDDO_ARCADE:-$(dirname "$HERE")}"
REPO="${KIDDO_EDITOR_REPO:-rc-kid/kiddo-makecode-webpage}"
TAG="${1:-editor-$(date +%Y%m%d-%H%M)}"
SITE="$HERE/static-site"
OUT="$HERE/build-logs/static-site.tar.gz"

[ -f "$SITE/index.html" ] || { echo "!! no site in $SITE: run ./build-static-site.sh first" >&2; exit 1; }

NOTES="Built from:"
for r in pxt pxt-arcade pxt-common-packages; do
    dirty=""
    [ -n "$(git -C "$WS/$r" status --porcelain)" ] && dirty=" (with uncommitted changes)"
    NOTES+=$'\n'"- $r: $(git -C "$WS/$r" branch --show-current) $(git -C "$WS/$r" rev-parse --short HEAD)$dirty"
done
echo "$NOTES"

mkdir -p "$(dirname "$OUT")"
echo ">> packing $SITE"
tar -czf "$OUT" -C "$SITE" .
echo ">> $(du -h "$OUT" | cut -f1); creating release $TAG in $REPO"
gh release create "$TAG" "$OUT" --repo "$REPO" --title "Editor $TAG" --notes "$NOTES"
echo ">> done; the deployment runs in https://github.com/$REPO/actions"
