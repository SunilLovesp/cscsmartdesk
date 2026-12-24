# CSC SmartDesk license server

Issues and checks licenses for CSC SmartDesk: free trials, license-key activation, device limits, renewals,
revocation and the offline grace period. Written in Dart (shelf + SQLite), one small process.

## How it is secured

- **Signed tokens.** The server signs every license token with its Ed25519 key (`SIGNING_KEY`). The app has only the
  public key, so it cannot be tricked by an edited or home-made token.
- **Device keys, not hardware IDs.** Each installation makes its own key pair and keeps the private key in the OS
  credential store. A token names that device's public key, and every request is signed with the private key (with
  a timestamp, ±10 minutes), so a copied token is useless on another computer. The machine id is only a secondary,
  hashed signal against repeated free trials.
- **Server-side decisions.** Activation, device limits, renewal and revocation are decided here. The app re-checks
  daily and works offline only until the token's `offlineUntil` (7 days by default); a clock set backwards is
  noticed.
- **No usable keys at rest.** License keys are shown once, at creation; the database stores only their SHA-256.
- No customer data is ever sent: only the device's public key and name, a hashed machine id and the app version.

## Set up

```sh
cd server
dart pub get
dart run bin/keygen.dart          # prints SIGNING_KEY (secret) and LICENSE_PUBLIC_KEY
```

Keep `SIGNING_KEY` secret: anyone with it can issue licenses. Choose an `ADMIN_TOKEN` of 32+ random characters.

Run locally:

```sh
SIGNING_KEY=... ADMIN_TOKEN=... DATABASE=licenses.db PORT=8080 dart run bin/server.dart
```

Settings (environment): `TRIAL_DAYS` (14), `OFFLINE_GRACE_DAYS` (7), `TRUST_PROXY=1` when behind your own proxy.

## Deploy

Any host that runs a container and gives it HTTPS and a persistent disk (Fly.io, Render, Railway, a VPS with
Caddy/nginx…). From the project root:

```sh
docker build -f server/Dockerfile -t smartdesk-license .
docker run -p 8080:8080 -v license-data:/data -e SIGNING_KEY=... -e ADMIN_TOKEN=... smartdesk-license
```

Serve it only over **HTTPS** (the app refuses plain HTTP except on localhost). Back up `/data/licenses.db`.

## Build the app against it

```sh
flutter build windows --release \
  --dart-define=LICENSE_SERVER_URL=https://license.example.com/ \
  --dart-define=LICENSE_PUBLIC_KEY=<from keygen> \
  --dart-define=LICENSE_PURCHASE_URL=https://example.com/buy      # optional
```

The GitHub Actions workflow does this when the repository secrets `LICENSE_SERVER_URL`, `LICENSE_PUBLIC_KEY` and
`LICENSE_PURCHASE_URL` are set. Builds without them are not connected to a server and lock nothing.

## Manage licenses

```sh
export SERVER_URL=https://license.example.com ADMIN_TOKEN=...
dart run bin/admin.dart create --plan pro --days 365 --devices 1 --licensee "Sharma CSC" --email owner@example.com
dart run bin/admin.dart create --plan lifetime --devices 2 --licensee "Verma CSC"
dart run bin/admin.dart list
dart run bin/admin.dart renew <license-id> --days 365 [--plan premium]
dart run bin/admin.dart revoke <license-id>            # unrevoke <license-id> to undo
dart run bin/admin.dart devices <license-id> --max 3
dart run bin/admin.dart remove-device <license-id> <device-id>
```

Plans: `basic`, `pro`, `premium`, `lifetime` (trials are started from the app). What each plan unlocks is set in the
app, `lib/features/license/domain/entitlements.dart`.

Payment is not built in: sell through your own page (`LICENSE_PURCHASE_URL`), then create or renew the license.

## API

| Route | Auth | |
|---|---|---|
| `POST /v1/trial` | device signature | start (or resume) the free trial |
| `POST /v1/activate` | device signature | `{licenseKey}` → token |
| `POST /v1/validate` | device signature | `{licenseId}` → fresh token |
| `POST /v1/deactivate` | device signature | `{licenseId}` frees the seat |
| `GET/POST /admin/...` | `Bearer ADMIN_TOKEN` | create, list, renew, revoke, devices |
| `GET /health` | – | `{ok: true}` |

Public routes are rate-limited per client address. Every change is written to the `events` table.

## Tests

```sh
cd packages/license_protocol && dart test
cd server && dart test
```
