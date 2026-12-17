# RenovateConnect for Mac · iPhone Simulator demo

Browse renovation ideas, compare contractors and open their portfolios in the iOS app. This demo runs the app, API and a temporary database on your Mac. You can browse as a guest without Docker, a signing team, an account in the app or any API keys.

## 1. Set up your Mac once

- Install the full [Xcode](https://apps.apple.com/us/app/xcode/id497799835) **26.2 or later** on a compatible Mac. Open it, accept the license and finish component installation. You can skip creating a project.
- In **Xcode → Settings → Components**, install an **iOS Simulator runtime 26.2 or later**. Under **Settings → Locations → Command Line Tools**, select the installed Xcode. The standalone command line tools alone cannot run Simulator.
- Install [Homebrew](https://brew.sh/) if needed. Follow the installer's **Next steps** to add it to your shell, then open a new Terminal window and check that `brew --version` works.
- Allow time and disk space for Xcode and the iOS runtime. Stay online for downloads and sample photos.

## 2. Start the demo

Paste this into **Terminal**. If a command fails, fix that step before continuing. The first command installs Node.js 22 and PostgreSQL 15. The launcher starts its own isolated database.

```bash
brew install node@22 postgresql@15
# Start in a folder where you want to keep the demo.
git clone --branch demo/mac-simulator --single-branch https://github.com/danielj01/RenovateConnect.git RenovateConnect-Demo
cd RenovateConnect-Demo
./demo-mac.sh
```

Keep Terminal open. Expect **8 contractors available**, then **Building the iOS app…**. The first build and iPhone startup can take a few minutes. You may see dependency and compiler warnings. Wait for **Demo running** and the welcome screen in Simulator.

## 3. Take a quick tour

1. Tap **Skip** on the welcome screen to browse as a guest.
2. In **Inspiration**, open a kitchen remodel and swipe through the photos.
3. In **Explore**, find **Peak Renovations LLC** in Chicago. Open its profile, portfolio and reviews.

<img src="docs/mac-demo.png" width="280" alt="Sample Inspiration feed with kitchen photos and room filters">

Use sample information only. AI estimates, payments, email and push notifications require separate integrations. No production database is connected.

## Stop or run again

Press **Control-C** in the original Terminal window and wait for cleanup. This removes the demo iPhone and temporary database, including changes you made. Your checkout stays in place. For a fresh demo in a new Terminal window, return to the folder where you cloned the repo and run these two lines.

```bash
cd RenovateConnect-Demo
./demo-mac.sh
```

## Troubleshooting

| What you see | What to do |
| --- | --- |
| Destination folder already exists | If it's this demo branch, use the two commands above. Otherwise clone into a different empty folder and use that path. |
| Missing Node, npm, initdb or pg_ctl | Run `brew install node@22 postgresql@15` and retry. No manual linking or database setup is needed. |
| Missing simctl, active developer directory error or no iOS runtime | Recheck step 1. Run `xcodebuild -version` and `xcrun simctl list runtimes` to confirm Xcode and an available iOS runtime. |
| Port 3000 is busy | Run `lsof -nP -iTCP:3000 -sTCP:LISTEN`. Stop the other server from its own terminal if you recognize it, then retry. |
| Demo running but no app visible | Bring Simulator to the front and look for **RenovateConnect Demo** in its Window menu. Check [local API health](http://127.0.0.1:3000/health) in your browser while the script is running. |
| Script reports local overrides | Use a fresh clone. Leave existing developer files intact. |

Tested on Apple silicon with macOS 26.6.2, Xcode 26.3, iOS Simulator 26.3, Node.js 22.24 and PostgreSQL 15.18.

<details>
<summary>Optional developer setup for working on the app (skip for the demo)</summary>

## Developer reference

### Features

- **Business discovery** — search and filter contractors by specialty, location, and rating
- **AI cost estimation** — upload photos of your space and get an instant renovation estimate
- **AI chatbot** — find the right contractor by describing your project in plain language
- **Direct messaging** — chat with businesses before committing
- **Promoted listings** — businesses can pay to appear at the top of search results

## Repo structure

```
renovate-connect/
├── api/          # Node.js + Express + Prisma (PostgreSQL) backend
├── ios/          # SwiftUI iOS application
└── docs/         # Architecture and API docs
```

## Full development prerequisites

- Node.js 20+
- PostgreSQL 15+
- Xcode 26.2+
- An [Anthropic API key](https://console.anthropic.com/) for AI features
- A [Stripe](https://stripe.com/) account for payments

## Manual development setup

### API

```bash
cd api
cp .env.example .env       # fill in your secrets
npm install
npx prisma migrate dev     # creates the database
npm run dev                # starts on :3000
```

### iOS

Open `ios/RenovateConnect/RenovateConnect.xcodeproj` in Xcode, set your team and bundle ID, then run on a simulator or device.

**Simulator:** nothing to configure. Debug builds default to `http://localhost:3000`, which reaches the API running on your Mac.

**Physical device:** the device can't reach `localhost`, so point it at your Mac
over the LAN. Copy the example config and fill in your Mac's mDNS name:

```bash
cd ios/RenovateConnect
cp Config/Local.xcconfig.example Config/Local.xcconfig
scutil --get LocalHostName    # e.g. "Your-MacBook-Air-123" -> use "Your-MacBook-Air-123.local"
```

Edit `API_BASE_URL` in `Config/Local.xcconfig`, then rebuild. The file is
gitignored — the dev host is never committed, because machine names and LAN
leases change and a stale one breaks everyone else's build. Both devices must
be on the same WiFi, and the API must bind `0.0.0.0` rather than `127.0.0.1`.
See BUILD_GUIDE.md section 4.4 for how the value reaches the app.

## Team

| Role | Owner |
|------|-------|
| iOS | |
| Backend | |

## Contributing

1. Branch off `main` — use `feature/`, `fix/`, or `chore/` prefixes
2. Open a PR; CI must pass before merge
3. Squash merge into `main`

</details>
