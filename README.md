# RenovateConnect

Explore home renovation ideas and find contractors in the iOS app. This branch runs the app and API on your Mac with eight sample contractors and a temporary database. No account, signing team, cloud keys or Docker required.

## Try it on a Mac

Install **Xcode 26.2 or later** and open it once to finish setup. In **Xcode → Settings → Components**, install an iOS 26.2 or newer Simulator runtime. You also need [Homebrew](https://brew.sh), Node.js 20+ and PostgreSQL 15. The commands below install the last two with Homebrew.

```bash
brew install node@22 postgresql@15
export PATH="$(brew --prefix node@22)/bin:$PATH"
git clone --branch demo/mac-simulator --single-branch https://github.com/danielj01/RenovateConnect.git
cd RenovateConnect
./demo-mac.sh
```

Keep Terminal open while Xcode builds and launches the simulator. The first run can take a few minutes. If you see a message about the active developer directory, select your Xcode installation under **Xcode → Settings → Locations → Command Line Tools**.

1. Tap **Skip** on the welcome screen to browse as a guest.
2. In **Inspiration**, open a kitchen remodel and swipe through the photos.
3. In **Explore**, look for **Peak Renovations LLC** in Chicago. Open its profile, portfolio and reviews.

<img src="docs/mac-demo.png" width="280" alt="The local Inspiration feed showing a sample kitchen remodel and room filters">

Press **Control-C** in Terminal to stop the API and remove the temporary simulator and its database. Run `./demo-mac.sh` again for fresh sample data. Use a clean clone with port 3000 free. No need to start a Homebrew database service.

The demo uses the real Debug app and local API. Photos load over the internet. Live AI estimates, payments, email and push delivery need separate integrations. Use sample information only.

---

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
- Xcode 15+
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
