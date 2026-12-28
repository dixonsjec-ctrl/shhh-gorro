#!/usr/bin/env bash
# Publishes the book page on its own free Firebase project. It never touches your other sites.
#   First time:  bash deploy.sh
#   Update:      bash deploy.sh          (it remembers the project)
#   Own address: bash deploy.sh book.dixoncreates.in   (after the domain is connected)
set -euo pipefail
cd "$(dirname "$0")"
FB="npx -y firebase-tools@latest"
KEEP="$HOME/.book-page-project"
OWNER="${OWNER:-$(gcloud config get-value account 2>/dev/null)}"
[ -n "$OWNER" ] || { echo "Run: gcloud auth login"; exit 1; }
if [ -s "$KEEP" ]; then P="$(cat "$KEEP")"; else
  P="real-travel-book-$(( RANDOM % 9000 + 1000 ))"
  echo "Creating a new Firebase project: $P"
  $FB projects:create "$P" --display-name "Real Travel book" --non-interactive
  echo "$P" > "$KEEP"
fi
echo "Project $P, owner $OWNER"
gcloud services enable firestore.googleapis.com identitytoolkit.googleapis.com --project "$P" --quiet
gcloud firestore databases describe --database='(default)' --project "$P" >/dev/null 2>&1 || { sleep 8; gcloud firestore databases create --location=asia-south1 --project "$P" --quiet; }
APP="$($FB apps:list WEB --project "$P" --json | node -pe 'const a=JSON.parse(require("fs").readFileSync(0)).result;a.length?a[0].appId:""')"
[ -n "$APP" ] || APP="$($FB apps:create WEB "Book page" --project "$P" --json | node -pe 'JSON.parse(require("fs").readFileSync(0)).result.appId')"
$FB apps:sdkconfig WEB "$APP" --project "$P" --json > .sdk.json
URL="https://${1:-$P.web.app}"
rm -rf build && mkdir build && cp -r site/. build/
node - "$URL" "$P" <<'N'
const fs=require('fs'),[,,url,p]=process.argv,s=JSON.parse(fs.readFileSync('.sdk.json')).result.sdkConfig;
const fb={apiKey:s.apiKey,authDomain:p+'.firebaseapp.com',projectId:p,appId:s.appId};
const logos=fs.existsSync('site/logos')?fs.readdirSync('site/logos').filter(f=>/^(amazon|flipkart|notionpress)\.(svg|png|webp)$/.test(f)):[];
let c=fs.readFileSync('build/config.js','utf8').replace('firebase:null','firebase:'+JSON.stringify(fb)).replace('logos:[]','logos:'+JSON.stringify(logos));fs.writeFileSync('build/config.js',c);
let h=fs.readFileSync('build/index.html','utf8').replaceAll('__URL__',url);fs.writeFileSync('build/index.html',h);
N
sed "s/__OWNER__/$OWNER/" firestore.rules.template > firestore.rules
sed "s/__P__/$P/g" firebase.template.json > firebase.json
$FB deploy --only hosting,firestore:rules --project "$P" --non-interactive
rm -f .sdk.json
echo
echo "LIVE       https://$P.web.app"
echo "NUMBERS    https://$P.web.app/track"
echo "One last step, once: switch on Google sign-in for your numbers page (Get started, Google, Enable, Save):"
echo "           https://console.firebase.google.com/project/$P/authentication/providers"
echo "Own address: https://console.firebase.google.com/project/$P/hosting/sites  then Add custom domain: book.dixoncreates.in"
