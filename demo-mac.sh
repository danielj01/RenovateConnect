#!/bin/bash
# Run from a clean checkout. No Render or third-party credentials needed.
set -euo pipefail
cd "$(dirname "$0")"
if [[ -e api/.env || -e api/prisma/.env || -e ios/RenovateConnect/Config/Local.xcconfig ]]; then
  echo 'Use a fresh clone without local overrides.' >&2
  exit 1
fi
if [[ "${1:-}" != --isolated ]]; then
  exec env -i LC_ALL=en_US.UTF-8 PATH="$PATH" HOME="$HOME" USER="$USER" TMPDIR="${TMPDIR:-/tmp}" /bin/bash ./demo-mac.sh --isolated
fi
if ! command -v brew >/dev/null; then
  echo "Install Homebrew and follow its Next steps to add brew to PATH. See README." >&2
  exit 1
fi
prefix=$(brew --prefix)
export PATH="$prefix/opt/node@22/bin:$prefix/opt/postgresql@15/bin:$PATH"
if ! xcrun --find simctl >/dev/null 2>&1; then
  echo "Open Xcode, finish setup and select Xcode under Settings > Locations > Command Line Tools." >&2
  exit 1
fi
echo "Using $(node -v 2>/dev/null || echo 'no Node.js') and $(pg_ctl --version 2>/dev/null || echo 'no PostgreSQL')."
for tool in node npm initdb pg_ctl xcodebuild; do command -v "$tool" >/dev/null || { echo "Missing $tool. See README."; exit 1; }; done
node -e 'if (+process.versions.node.split(".")[0]<20) process.exit(1)' || { echo 'Install Node.js 20 or newer.'; exit 1; }
if lsof -nP -iTCP:3000 -sTCP:LISTEN >/dev/null; then echo 'Port 3000 is busy. Free it before running the demo.'; exit 1; fi
runtime=$(xcrun simctl list runtimes -j | node -e '
const r=JSON.parse(require("fs").readFileSync(0)).runtimes.filter(x=>x.isAvailable && x.identifier.includes(".iOS-") && parseFloat(x.version)>=26.2).pop();
if (!r) {console.error("Install iOS Simulator 26.2+ in Xcode Settings > Components."); process.exit(1)}
console.log(r.identifier)')
tmp=$(mktemp -d /tmp/rc-demo.XXXXXXXX)
cleanup() {
  if [[ -n "${api:-}" ]]; then kill "$api" 2>/dev/null || true; fi
  if [[ -n "${sim:-}" ]]; then
    xcrun simctl shutdown "$sim" 2>/dev/null || true
    xcrun simctl delete "$sim" || true
  fi
  if [[ -f "$tmp/db/postmaster.pid" ]]; then pg_ctl -D "$tmp/db" -m fast -w stop || return; fi
  rm -rf "$tmp"
}
trap cleanup EXIT
trap 'exit 130' INT TERM
echo 'Installing API dependencies…'
cd api
npm ci --no-audit --no-fund
initdb -D "$tmp/db" -U demo -A trust -E UTF8 --locale=C >/dev/null
pg_ctl -D "$tmp/db" -l "$tmp/pg.log" -o "-p 55439 -h '' -k $tmp" -w start || { cat "$tmp/pg.log"; exit 1; }
export DATABASE_URL="postgresql://demo@localhost:55439/postgres?host=$tmp"
export JWT_SECRET="$(openssl rand -hex 32)" NODE_ENV=development
./node_modules/.bin/prisma generate
./node_modules/.bin/prisma migrate deploy
node prisma/seed.js
node -e 'require("./src/app").listen(3000,"127.0.0.1",()=>console.log("Local API ready"))' &
api=$!
for i in {1..30}; do
  kill -0 "$api"
  if curl -fs http://127.0.0.1:3000/health >/dev/null; then break; fi
  sleep 1
done
curl -fsS http://127.0.0.1:3000/businesses | node -e '
const data=JSON.parse(require("fs").readFileSync(0));
if(!data.businesses?.length) throw Error("No demo contractors");
console.log(data.total,"contractors available")'
cd ../ios/RenovateConnect
echo 'Building the iOS app…'
sim=$(xcrun simctl create "RenovateConnect Demo" com.apple.CoreSimulator.SimDeviceType.iPhone-16-Pro "$runtime")
xcodebuild -quiet -scheme RenovateConnect -configuration Debug -destination "id=$sim" \
  -derivedDataPath "$tmp/build" CODE_SIGNING_ALLOWED=NO API_BASE_URL= PRODUCT_BUNDLE_IDENTIFIER=app.renovateconnect.localdemo build
echo 'Starting the temporary iPhone. Wait for the welcome screen…'
xcrun simctl boot "$sim"
open -a Simulator --args -CurrentDeviceUDID "$sim"
xcrun simctl bootstatus "$sim" -b
xcrun simctl install "$sim" "$tmp/build/Build/Products/Debug-iphonesimulator/RenovateConnect.app"
xcrun simctl launch "$sim" app.renovateconnect.localdemo
echo 'Demo running. Press Control-C here to stop and remove this demo session.'
wait "$api"
