#!/usr/bin/env bash
# 🤖 Build the marketing site and publish it to Carloku: the static app
# eleven-website on the "eleven" account, served from every Carloku edge at
# elevenmessenger.com (and www, which _redirects folds into the apex).
#
#   ./deploy.sh              build main and put it live
#   ALLOW_BRANCH=1 ./deploy.sh   publish the current branch instead (only
#                                before cutover, or knowingly: it goes live)
#
# `carlos deploy` ships the built _site, promotes it and waits until the app's
# address serves the new version (every static response carries
# X-Carlos-Version). Undo with `carlos rollback --account eleven --app
# eleven-website`. The previous GitHub Pages path is deploy-gh-pages.sh, kept
# only while DNS can still be rolled back to Pages.
set -euo pipefail
cd "$(dirname "$0")"

CARLOS="${CARLOS:-carlos}"
ACCOUNT="${CARLOKU_ACCOUNT:-eleven}"
APP="${CARLOKU_APP:-eleven-website}"
CHANNEL="${CARLOKU_CHANNEL:-edge}"

die() { echo "deploy.sh: $*" >&2; exit 1; }

[ -z "$(git status --porcelain)" ] || die "uncommitted changes; commit or stash first"
branch="$(git rev-parse --abbrev-ref HEAD)"
if [ "$branch" != main ] && [ "${ALLOW_BRANCH:-}" != 1 ]; then
  die "on '$branch', not main. Deploy from main, or ALLOW_BRANCH=1 to publish this branch"
fi

npm ci
rm -rf _site
npx @11ty/eleventy                 # -> _site (with _redirects)

sha="$(git rev-parse --short HEAD)"
"$CARLOS" deploy --account "$ACCOUNT" --app "$APP" --kind static \
  --channel "$CHANNEL" --version "$sha" \
  --label "website $sha: $(git log -1 --format=%s | cut -c1-80)" \
  ./_site

echo "Published $sha to $APP. Check: curl -sI https://elevenmessenger.com/ | grep -i x-carlos-version"
