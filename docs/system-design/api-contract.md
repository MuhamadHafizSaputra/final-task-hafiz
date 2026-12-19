# API & Device Integration Contract (`v1`)

- **Status:** Draft `v1.0` (18 December 2026) — ready for Hafiz & Lutfi sign-off before coding
- **Architecture:** Mobile App (Expo/React Native) & ESP32 Scale → **Next.js API (HTTPS)** → **PostgreSQL (`sheep_recording` private schema)**
- **Authoritative References:** [SRS](../requirements/srs-penimbangan-domba.tex) · [Database Schema](sheep-recording/schema.sql) · [Proposal Bab 3](../../template/proposal/chapters/bab3-metodologi.tex)

---

## 1. Global Conventions

| Aspect | Convention |
|---|---|
| Base URL | `https://<api-host>/api/v1` |
| Content-Type | `application/json; charset=utf-8` |
| Timestamps | ISO-8601 UTC with `Z` suffix, e.g. `2026-12-18T08:15:30.200Z` |
| Calendar Dates | `YYYY-MM-DD` (farm local calendar date per `farms.time_zone`, e.g. `Asia/Jakarta`) |
| UUIDs | Lowercase UUIDv4 (or UUIDv7). ESP32 generates `pass_id` once per confirmed RFID pass; mobile client generates `entry_id` once per form save attempt (reused across retries). |
| Weight Units | Final weight `local_weight_kg` in kilograms (`kg`); `raw_unit` explicit (e.g. `kg` or `g`). |
| Contract Version | `"1.0"` (sent as `contract_version` on every weighing pass upload). |

### Standard Error Envelope
Every `4xx` / `5xx` response returns:
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Human-readable explanation",
    "field": "born_alive",
    "details": {}
  }
}
```

---

## 2. ESP32 Device API (`/api/v1/device/*`)

### 2.1 Device Authentication (`MT-02`)
Every ESP32 request over HTTPS MUST include:
```http
X-Device-Code: SCALE-BANTUL-01
Authorization: Bearer <32-byte-hex-or-base64url-device-secret>
```
- The Next.js server computes `SHA-256(secret)` and verifies it against `sheep_recording.scales.api_key_hash` where `device_code = X-Device-Code` and `enabled = true`.
- Credentials MUST NEVER be logged in server logs, serial test exports, or `trial_observations`.
- ESP32 firmware MUST validate TLS using the server's Root CA certificate (e.g. ISRG Root X1 for Let's Encrypt); do not disable TLS verification in production/field tests.

### 2.2 Clock Status & `measured_at` Semantics
- **`measured_at` definition:** MUST equal `sampled_at` of the final sample in the accepted stable window (`sample_no = window_end_no`). Both `store_pass()` and the `complete_pass` trigger reject mismatches.
- **`clock_status` enum (computed on ESP32):**
  - `"trusted"`: DS3231 RTC Oscillator Stop Flag (OSF) is clear AND clock has been verified/synced against NTP or server `server_time` within agreed tolerance.
  - `"uncertain"`: DS3231 battery loss / OSF flag set / unverified drift since boot.
  - `"unknown"`: RTC unreadable or no valid epoch time.
- **Server future-skew guard:** If `clock_status = "trusted"` but `measured_at > now() + interval '5 minutes'` (exact threshold to confirm with Lutfi), Next.js downgrades/rejects or flags per agreed rule before acceptance.

---

### 2.3 Upload Complete Weighing Pass (`UP-01`–`UP-04`, `RK-01`–`RK-04`)

`POST /api/v1/device/passes`

#### Request Body (Standard Format)
```json
{
  "contract_version": "1.0",
  "pass_id": "01941234-abcd-7000-8000-000000000001",
  "batch_id": "01941234-0000-7000-8000-000000000001",
  "batch_opened_at": "2026-12-18T07:30:00.000Z",
  "original_tag": "900118001234567",
  "measured_at": "2026-12-18T07:35:12.400Z",
  "clock_status": "trusted",
  "first_sample_no": 1,
  "last_sample_no": 45,
  "window_start_no": 26,
  "window_end_no": 45,
  "local_weight_kg": 31.42,
  "rule_version": "ma5-sd0.15-w20-cal20261215",
  "raw_unit": "kg",
  "samples": [
    { "sample_no": 1, "sampled_at": "2026-12-18T07:35:08.000Z", "raw_value": 29.85 },
    { "sample_no": 2, "sampled_at": "2026-12-18T07:35:08.100Z", "raw_value": 30.90 }
  ]
}
```
- `batch_id` and `batch_opened_at` are **optional**. If omitted (`null`), the pass binds directly to `scale_id`. If `batch_id` is sent for an offline-opened batch, include `batch_opened_at` so `store_pass()` auto-registers the batch safely.
- **Optional Compact Sample Wire Format (ESP32 RAM optimization):** For long unstable passes (e.g. 300–600 samples at 10 Hz), ESP32 may instead send:
  ```json
  "sample_base_at": "2026-12-18T07:35:08.000Z",
  "samples_compact": [[1, 0, 29.85], [2, 100, 30.90]]
  ```
  where each tuple is `[sample_no, offset_ms_from_base, raw_value]`. Next.js expands `samples_compact` into `{ sample_no, sampled_at, raw_value }` before invoking `sheep_recording.store_pass()`. Confirm with Lutfi which format firmware will emit (supporting both in Next.js is trivial).

#### Responses & Required ESP32 MicroSD Queue Action (`TB-06`)

| HTTP Status | `storage_state` / `error.code` | Server Effect | Required ESP32 Action on microSD |
|---|---|---|---|
| `200 OK` / `201 Created` | `"stored"` (returns `pass_id`, `receipt_id`, `outcome`) | Pass + samples + decision durably committed (or idempotent retry matched existing digest). | Verify returned `pass_id` matches head-of-queue and `receipt_id` is non-empty, then **remove from active FIFO queue** and proceed to next pass (even if `outcome != "official"`). |
| `409 Conflict` | `"conflict"` (`receipt_id: null`) | Original stored pass untouched; submitted payload logged in `upload_conflicts`. | **DO NOT delete.** Move file from `/queue/` to `/quarantine/` (preserving local copy per `UP-03`/`U-10`) and **advance FIFO queue** so subsequent passes are not blocked. |
| `400 Bad Request` / `422 Unprocessable Entity` | `VALIDATION_ERROR` | Transaction rolled back; zero partial rows; NOT logged in `upload_conflicts`. | **DO NOT loop forever.** Move file from `/queue/` to `/quarantine/` with error log and **advance FIFO queue**. |
| `401 Unauthorized` / `403 Forbidden` | `DEVICE_UNAUTHORIZED` | Rejected before DB write. | Keep file in `/queue/`, pause upload loop, show error indicator/log for operator. |
| `429` / `5xx` / Timeout / Connection drop | Transient failure | Unknown or uncommitted. | **Keep at head of `/queue/`**, retry with exponential backoff (e.g. 2 s → 5 s → 10 s → 30 s cap). |

#### Example `200`/`201` Response
```json
{
  "pass_id": "01941234-abcd-7000-8000-000000000001",
  "storage_state": "stored",
  "receipt_id": "f83d9a12-71c0-4a8e-9b1f-3a0123456789",
  "decision": {
    "outcome": "official",
    "assignment_active_at_decision": true
  },
  "server_time": "2026-12-18T07:35:14.012Z"
}
```

#### Example `409 Conflict` Response
```json
{
  "pass_id": "01941234-abcd-7000-8000-000000000001",
  "storage_state": "conflict",
  "receipt_id": null,
  "error": {
    "code": "PASS_PAYLOAD_CONFLICT",
    "message": "Existing pass_id has a different canonical payload; original evidence preserved."
  }
}
```

---

### 2.4 Device Poll & Heartbeat (`TG-02`, `TG-03`, `UP-01`)

`POST /api/v1/device/poll`

Called periodically by ESP32 over HTTPS (provisional: every **2–3 s** while idle/powered on, or immediately on reconnect). Combines heartbeat/queue telemetry with pending scan-request checks in a single round-trip.

#### Request Body
```json
{
  "firmware_version": "0.1.0",
  "scale_state": "idle",
  "queued_pass_count": 0,
  "device_time": "2026-12-18T07:40:00.000Z"
}
```
- Updates `scales.last_seen_at = now()`, `firmware_version`, `reported_queue_count`, and `queue_reported_at = now()`.
- Automatically marks any overdue `waiting` (`now() >= ready_expires_at`) or `ready` (`now() >= scan_expires_at`) requests for this scale as `expired`.

#### Response Body (`200 OK`)
When no scan request is pending:
```json
{
  "server_time": "2026-12-18T07:40:00.120Z",
  "active_scan_request": null
}
```
When a scan request is waiting or ready:
```json
{
  "server_time": "2026-12-18T07:40:00.120Z",
  "active_scan_request": {
    "request_id": "9a71c222-3f4a-4c6e-9c1a-000000000042",
    "state": "waiting",
    "ready_expires_at": "2026-12-18T07:40:12.000Z",
    "scan_expires_at": null
  }
}
```
- If ESP32 is currently in scan mode for a `request_id` and `active_scan_request` returns `null` or a different `request_id`, ESP32 treats its local request as cancelled/expired and immediately returns to default weighing mode (`TG-03`).

---

### 2.5 Acknowledge Scan Request (`TG-02`)

`POST /api/v1/device/scan-requests/:requestId/ack`

#### Request Body
```json
{
  "status": "ready"
}
```
(`"ready"` when scale is idle and enters RFID scan mode; `"busy"` when scale is actively weighing a sheep.)

#### Behavior & Responses
- `200 OK`:
  - If `"ready"` and request is `waiting` with `now() < ready_expires_at`: sets `state = 'ready'`, `ready_at = now()`, `scan_expires_at = ready_at + interval '45 seconds'` (30–60 s configurable), returns `{ request_id, state: "ready", scan_expires_at }`.
  - If `"busy"` and request is `waiting` with `now() < ready_expires_at`: sets `state = 'busy'`, `busy_at = now()`, returns `{ request_id, state: "busy" }`.
- `409 Conflict` (`REQUEST_NOT_ACTIVE`): Request already expired, cancelled, or acknowledged; ESP32 MUST return to default weighing mode.

---

### 2.6 Submit Scanned Tag Result (`TG-03`)

`POST /api/v1/device/scan-requests/:requestId/result`

#### Request Body
```json
{
  "scanned_tag": "900118009876543"
}
```
#### Behavior & Responses
- `200 OK`: Only if request belongs to this authenticated `scale_id`, `state = 'ready'`, and `now() < scan_expires_at`. Sets `state = 'scanned'`, `scanned_at = now()`, `scanned_tag = btrim(scanned_tag)`. ESP32 returns to default weighing mode.
- `409 Conflict` (`REQUEST_EXPIRED` or `REQUEST_CANCELLED`): Late or cancelled scan rejected without modifying any profile; ESP32 returns to default weighing mode.

---

## 3. Mobile App API (`/api/v1/*`)

### 3.1 User Authentication & Farm Scoping (`MT-01`, `AP-01`, `U-12`, `U-15`)
- Mobile app authenticates via Supabase Auth and sends `Authorization: Bearer <access_token>` on every request.
- Next.js validates the JWT via Supabase Auth, queries `sheep_recording.farm_members` (`account_id = user.id AND enabled = true`), and attaches `(farm_id, member_id, role)` to the request context.
- Every query filters by `farm_id`. Attempting to access a `sheep_id`, `scale_id`, or `request_id` outside the member's `farm_id` returns `403 Forbidden` or `404 Not Found` (never leaks cross-farm data).
- On `401 Unauthorized` (expired session) or logout, the mobile app MUST clear all in-memory/local query caches and redirect to Sign In (`AP-01`, `U-15`).

### 3.2 Session & Farm Context
| Method & Path | Purpose | Key Response Fields |
|---|---|---|
| `GET /api/v1/me` | Active user profile, farm context, and scale status | `member_id`, `display_name`, `role`, `farm: { farm_id, name, time_zone }`, `scales: [{ scale_id, device_code, display_name, last_seen_at, reported_queue_count, queue_reported_at }]` |

### 3.3 Sheep Profiles (`PR-01`)
| Method & Path | Purpose | Request / Query | Response |
|---|---|---|---|
| `GET /api/v1/sheep` | List/search sheep in farm | `?q=<name\|marks\|tag>&status=active\|sold\|deceased\|all` | `{ items: [{ sheep_id, display_name, identifying_marks, breed, sex, status, active_tag_code, latest_weight_kg, latest_measured_at }] }` |
| `POST /api/v1/sheep` | Create profile (tag not required) | `{ display_name, identifying_marks?, breed?, sex?, birth_date?, birth_precision?, dam_id?, sire_id? }` | `201 Created` with permanent `sheep_id` |
| `GET /api/v1/sheep/:sheepId` | Open single sheep profile | — | Full sheep fields + `active_assignment` + `dam`/`sire` summary + `trend` + optional `age_assessment` |
| `PATCH /api/v1/sheep/:sheepId` | Update descriptive fields or status | `{ display_name?, identifying_marks?, breed?, sex?, birth_date?, birth_precision?, status?, dam_id?, sire_id? }` | `200 OK` (permanent `sheep_id` unchanged; updates `updated_at`, sets `status_changed_at` when status changes) |

### 3.4 Maintenance Records (`PR-02`–`PR-05`, `AP-02`, `U-01`, `U-15`)
| Method & Path | Purpose | Notes |
|---|---|---|
| `GET /api/v1/sheep/:sheepId/records` | Unified maintenance timeline (`?category=all\|health\|feed\|reproduction`) | `UNION ALL` of active rows (`deleted_at IS NULL`) joined with `farm_members.display_name`, ordered `event_date DESC, recorded_at DESC, entry_id DESC`. |
| `POST /api/v1/sheep/:sheepId/records/health` | Create health record | Requires client UUID `entry_id`, `event_date`, `kind` (`observation\|vaccination\|medication\|care`), `detail`, optional `amount`+`unit` (paired & `>0`, only for `vaccination`/`medication`), `lot_number`, `practitioner`, `reason_or_result`, `notes`. |
| `POST /api/v1/sheep/:sheepId/records/feed` | Create feed record | Requires client UUID `entry_id`, `event_date`, `feed_name`, optional `amount` (`>0`) + `unit` (`kg\|g\|liter\|porsi`) paired together, `notes`. |
| `POST /api/v1/sheep/:sheepId/records/reproduction` | Create reproduction record (on dam profile) | Requires client UUID `entry_id`, `event_date`, `kind` (`mating\|pregnancy_check\|birth`) + subtype fields (`sire_id != dam_id`, `pregnancy_result`, `total_born >= 1`, `0 <= born_alive <= total_born`). |
| `PATCH /api/v1/sheep/:sheepId/records/:category/:entryId` | Edit typo in maintenance record | Updates editable fields + sets `updated_at = now()`, `updated_by = member_id`. Rejects if `deleted_at IS NOT NULL`. |
| `DELETE /api/v1/sheep/:sheepId/records/:category/:entryId` | Soft-delete maintenance record | Sets `deleted_at = now()`, `deleted_by = member_id`. Preserves audit row in DB. |

**Idempotency Contract (`AP-02`, `U-15`):**
- On `POST .../records/*`, if PostgreSQL raises unique violation (`23505`) on `entry_id`:
  - Server loads the existing row and compares `(farm_id, sheep_id/dam_id, recorded_by)` and normalized content fields.
  - If identical → return `200 OK` with the existing record (no duplicate created on lost response retry).
  - If different → return `409 Conflict` (`ENTRY_ID_CONFLICT`).
  - Creating a *second* distinct activity with identical content uses a **new client UUID `entry_id`**, producing two valid rows as required by `AP-02` and `U-15`.

### 3.5 RFID Scan Requests & Tag Assignment (`TG-01`–`TG-06`, `U-02`–`U-04`)
| Method & Path | Purpose | Transaction & Concurrency Rules |
|---|---|---|
| `POST /api/v1/scan-requests` | Start first-tag or replacement scan | Body: `{ sheep_id, scale_id, expected_assignment_id: uuid \| null }`. Verifies same `farm_id` and that `expected_assignment_id` matches current active tag. Expires overdue rows for `scale_id`; if another non-expired `waiting`/`ready` request exists on `scale_id`, returns `409 SCALE_SCAN_IN_PROGRESS`. Creates row with `ready_expires_at = now() + 15s`. |
| `GET /api/v1/scan-requests/:requestId` | Poll scan status (mobile polls ~1 s) | Auto-transitions overdue `waiting`/`ready` rows to `expired`. Returns `{ request_id, state, scanned_tag, ready_expires_at, scan_expires_at }`. |
| `POST /api/v1/scan-requests/:requestId/cancel` | Cancel scan (`waiting`, `ready`, or `scanned`) | Sets `state = 'cancelled'`. Leaves `tag_assignments` untouched. |
| `POST /api/v1/scan-requests/:requestId/commit` | Save scanned tag to sheep profile | `BEGIN` (`READ COMMITTED`) → lock `farms` row `FOR NO KEY UPDATE` → lock `scan_requests` row → if already `saved`, return existing assignment idempotently; else verify `state = 'scanned'`, re-verify current active assignment equals `expected_assignment_id`, verify `scanned_tag` has no active assignment in `farm_id`, set `effective_at = clock_timestamp()`, close old assignment (`ends_at = effective_at, removed_by = member_id`) if present, insert new assignment (`starts_at = effective_at, assigned_by = member_id`), set `state = 'saved', saved_assignment_id`, `COMMIT`. On conflict (`23P01` exclusion violation or changed `expected_assignment_id`), rollback atomically and return `409`. |
| `POST /api/v1/sheep/:sheepId/tags/remove` | *Lepas tag RFID* (`TG-06`) | Body: `{ expected_assignment_id }`. Same `farms` row lock → closes active assignment with `ends_at = clock_timestamp(), removed_by = member_id`. |
| `GET /api/v1/sheep/:sheepId/tags` | View tag assignment history | Returns all `tag_assignments` for `sheep_id` ordered by `starts_at DESC` (with `assigned_by_name`, `removed_by_name`). |

### 3.6 Official Weight History & Trends (`PR-06`–`PR-08`, optional `PR-09`)
`GET /api/v1/sheep/:sheepId/weights`

Returns:
```json
{
  "sheep_id": "...",
  "weights": [
    {
      "pass_id": "...",
      "assignment_id": "...",
      "measured_at": "2026-11-01T02:10:00.000Z",
      "weight_kg": 30.0,
      "assignment_active_at_decision": true
    },
    {
      "pass_id": "...",
      "assignment_id": "...",
      "measured_at": "2026-11-15T02:05:00.000Z",
      "weight_kg": 31.4,
      "assignment_active_at_decision": false
    }
  ],
  "trend": {
    "previous_at": "2026-11-01T02:10:00.000Z",
    "latest_at": "2026-11-15T02:05:00.000Z",
    "previous_kg": 30.0,
    "latest_kg": 31.4,
    "change_pct": 4.7,
    "daily_gain_g": 100,
    "status": "ok"
  },
  "age_assessment": {
    "enabled": false,
    "assessment": "no_reviewed_reference"
  },
  "scale_sync_status": [
    {
      "scale_id": "...",
      "display_name": "Timbangan Kandang Utama",
      "reported_queue_count": 0,
      "queue_reported_at": "2026-12-18T07:40:00.000Z"
    }
  ]
}
```
- `trend.status` values for unambiguous UI states (`PR-08`): `"ok"`, `"insufficient_data"` (< 2 official weights), `"same_day"` (`d = 0`, `change_pct` present, `daily_gain_g: null`), `"invalid_baseline"` (`w_1 <= 0`).

### 3.7 Tester & Audit Endpoints (`MT-04`, `role IN ('tester', 'admin')`)
| Method & Path | Purpose |
|---|---|
| `GET /api/v1/audit/passes` | Filter passes by `pass_id`, `scale_id`, `original_tag`, or `outcome` (`official\|no_assignment\|ambiguous_assignment\|untrusted_clock`); includes `assignment_active_at_decision`, sample count, and linked `upload_conflicts`. |
| `GET /api/v1/audit/passes/:passId` | Full pass header, ordered raw `weighing_samples`, `pass_decisions`, and `upload_conflicts` for thesis traceability (`MT-04`, `U-08`–`U-14`). |
| `POST /api/v1/audit/observations` | Create a `trial_observations` entry (`reference_kg`, `fully_on_platform`, `warning_count`, `local_outcome`, `evidence_ref`) for field testing (`U-06`, `MT-06`). |

---

## 4. Sign-Off Checklist with Lutfi Before Coding

| Parameter | Provisional Default | Status |
|---|---|---|
| Base URL & TLS Root CA | Next.js HTTPS host + ISRG Root X1 | Confirm hosting before ESP32 flashing |
| Sample wire format | Support both `samples` and `samples_compact` | Confirm firmware choice (compact saves ~65% RAM) |
| `batch_id` usage | Optional (`null` allowed unless ESP32 tracks batches) | Confirm whether ESP32 starts explicit batches |
| `clock_status` rule & max skew | DS3231 OSF clear + NTP/server sync; max future skew `5 min` | Confirm exact firmware check |
| Scan poll interval & timeouts | Poll every `2–3 s`; `ready_expires_at = 15 s`; `scan_expires_at = 45 s` | Validate with partner farmer |
| Quarantine behavior (`TB-06`) | Move `409` / `400` passes to `/quarantine/` on microSD | Confirm firmware folder layout |
| `rule_version` string format | e.g. `ma5-sd0.15-w20-calYYYYMMDD` | Confirm filter & stability threshold with Lutfi |
