# FLOUR private sync Worker (initial integration scaffold)

This folder is a Cloudflare **Worker API**, not a static website. It is intended
to fix the current `Could not detect a directory containing static files` error
by declaring `main: src/index.js` in `wrangler.jsonc`.

## Important privacy status

- This is an authenticated API scaffold, not a public app or public signup.
- `workers.dev` is an internet-reachable hostname. The `/health` route is public
  and reveals only a generic status. All data routes require a device token.
- Device enrollment requires the secret `ENROLLMENT_SECRET`.
- Never put `ENROLLMENT_SECRET` or device tokens in GitHub, APK, EXE, or source.
- Do not upload real customer/order data during initial testing.
- `workers_dev: true` enables a workers.dev hostname. It does NOT mean public
  signup is enabled. If you later disable workers.dev, configure a private
  hostname/Access path; API authentication remains mandatory regardless.

## 1. Create D1

In Cloudflare Dashboard: Storage & databases -> D1 SQL Database -> Create.
Use `flour-private-sync-db`. Copy its database ID into `wrangler.jsonc`.

Run `schema.sql` against this database using the D1 console or:
`npx wrangler d1 execute flour-private-sync-db --remote --file=./schema.sql`

## 2. Set enrollment secret

Generate a random secret of at least 32 characters, then set it as a Worker
secret (do not commit it):
`npx wrangler secret put ENROLLMENT_SECRET`

## 3. Build/deploy from this folder

Set the Cloudflare Git build Root directory to `cloudflare-worker` if this
folder is placed at the repository root under that name. Use:
- Build command: (leave empty)
- Deploy command: `npx wrangler deploy`
- Root directory: `cloudflare-worker`

The repository must contain `cloudflare-worker/wrangler.jsonc` and
`cloudflare-worker/src/index.js`. Pin Wrangler in package.json for repeatable
builds before enabling automatic deploys. Do not deploy until the D1 ID and
secret are configured and the source has been reviewed.

## 4. API contract (client changes required)

Enrollment:
`POST /devices/register` with header `X-Enrollment-Key` and JSON:
`{ "device_id":"...", "name":"...", "platform":"windows|android", "app_version":"...", "schema_version":1 }`
The response returns `device_token` once. Store it in OS secure storage.

Authenticated calls require:
- `X-Device-Id: <device_id>`
- `X-Device-Token: <device_token>`

Push: `POST /sync/push` JSON `{ "device_id":"...", "changes":[...] }`
Pull: `GET /sync/pull?since=0&limit=200`

The existing sample Dart client currently sends optional `X-Api-Key` and
therefore is NOT compatible yet. Update it to send the per-device headers and
use the enrollment flow. The Windows client must receive the same treatment.
Do not embed the enrollment secret in either client.

## 5. Security review still required before real data

This scaffold provides per-device bearer authentication, tenant-scoped pulls,
and a strict table allowlist. It is not yet production-certified. Before real
data, test concurrency/idempotency, backup/restore, token revocation/rotation,
schema validation per business table, rate limiting, origin policy, and
conflict handling. The current conflict policy is remote-wins on version
mismatch; review against the app's required business rules.

## Routes
- `GET /health` — generic unauthenticated health check only.
- `POST /devices/register` — requires `X-Enrollment-Key`.
- `POST /sync/push` — requires device ID + device token.
- `GET /sync/pull` — requires device ID + device token; tenant scoped.
