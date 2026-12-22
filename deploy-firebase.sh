#!/usr/bin/env bash
# Puts docs/ live on Firebase Hosting as its own site. Usage: bash deploy-firebase.sh PROJECT SITE [update]
# Without "update" it only creates a brand-new site, so it can never replace another one.
set -euo pipefail
cd "$(dirname "$0")"; P="$1"; S="$2"
FB="$(command -v firebase || echo 'npx -y firebase-tools@latest')"
[ "${3:-}" = update ] || $FB hosting:sites:create "$S" --project "$P" --non-interactive
rm -rf build; cp -r docs build; rm -f build/.nojekyll
sed -i "s#dixonsjec-ctrl.github.io/shhh-gorro#$S.web.app#g; /http-equiv=\"Content-Security-Policy\"/d" build/index.html
sed -i 's#hosted on GitHub Pages. Like any web host, GitHub receives#hosted on Google Firebase. Like any web host, Google receives#' build/privacy.html
sed "s/\"site\":\"\"/\"site\":\"$S\"/" firebase.template.json > firebase.json
$FB deploy --only "hosting:$S" --project "$P" --non-interactive
echo "LIVE https://$S.web.app"
