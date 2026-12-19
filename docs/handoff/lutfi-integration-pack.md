# Paket Integrasi Firmware ESP32 (`lutfi-integration-pack`, `v1.0`)

- **Untuk:** Hafiz (Aplikasi & Backend Next.js) dan Lutfi (Timbangan & Firmware ESP32)
- **Dokumen acuan:** [api-contract.md](../system-design/api-contract.md) · [schema.sql](../system-design/sheep-recording/schema.sql) · [SRS (TB-01–TB-06, UP-01–UP-04, TG-01–TG-03, MT-02)](../requirements/srs-penimbangan-domba.tex)
- **Status:** **Draf `v1.0` — seluruh 7 parameter di bawah masih `[ ] Menunggu Konfirmasi`** sebelum flashing firmware lapangan.

---

## 1. Lembar Persetujuan Kontrak (1 Halaman — 7 Parameter)

Merujuk pada [api-contract.md Bagian 4](../system-design/api-contract.md#L315-L325):

| # | Parameter Kontrak | Nilai Sementara (Provisional) | Keputusan Final / Catatan | Status |
|---|---|---|---|---|
| 1 | **Base URL & TLS Root CA** | `https://<api-host>/api/v1` dengan pinning sertifikat **Let's Encrypt ISRG Root X1** (tanpa `setInsecure()`) | Host final: `___________________` | `[ ] Menunggu Konfirmasi` |
| 2 | **Format kawat sampel** | Server mendukung keduanya: `samples` (objek) dan **`samples_compact`** (`[sample_no, offset_ms_from_base, raw_value]` + `sample_base_at`, hemat ~65% RAM ESP32) | Pilih: `[ ] samples_compact` / `[ ] samples` | `[ ] Menunggu Konfirmasi` |
| 3 | **Penggunaan `batch_id`** | Opsional (`null` / dihilangkan diperbolehkan). Bila ESP32 membuka batch luring, wajib sertakan `batch_opened_at` ISO-8601 UTC agar `store_pass()` mendaftarkan batch otomatis. | `[ ] Tidak dipakai` / `[ ] Dipakai` | `[ ] Menunggu Konfirmasi` |
| 4 | **Aturan `clock_status` & batas *future skew*** | `"trusted"` jika DS3231 OSF = 0 **dan** sinkron NTP / `server_time` dalam toleransi; `"uncertain"` jika OSF set / drift tak terverifikasi; `"unknown"` jika RTC gagal dibaca. Batas *future skew* server sementara **`5 menit` (`300 s`)**. | Toleransi drift & skew final: `________ s` | `[ ] Menunggu Konfirmasi` |
| 5 | **Interval polling & timeout pindai** | Idle poll `POST /device/poll` setiap **`2–3 s`** (referensi: `2,5 s`); `ready_expires_at = 15 s`; `scan_expires_at = 45 s` sejak `ready_at` (SRS: 30–60 s). | Poll: `___ s`, ready: `___ s`, scan: `___ s` | `[ ] Menunggu Konfirmasi` |
| 6 | **Perilaku karantina microSD (`TB-06`)** | Hapus dari `/queue/` **hanya** pada `200`/`201` dengan `pass_id` cocok & `receipt_id` tidak kosong. Pindahkan `409` / `400` / `422` ke **`/quarantine/`** (+ file `.err`) agar antrean FIFO tidak macet (*head-of-line blocking*). Pertahankan di `/queue/` pada `401`/`403`/`429`/`5xx`/timeout. | Layout folder: `/queue/` & `/quarantine/` | `[ ] Menunggu Konfirmasi` |
| 7 | **Format string `rule_version`** | Contoh: `ma5-sd0.15-w20-calYYYYMMDD` (mencerminkan filter, ambang SD, panjang jendela, tanggal kalibrasi) | Format final: `___________________` | `[ ] Menunggu Konfirmasi` |

**Tanda Tangan Persetujuan**

| Peran | Nama | Tanda Tangan | Tanggal |
|---|---|---|---|
| Aplikasi & Backend | Muhamad Hafiz Saputra | ____________________ | ____ / ____ / 202__ |
| Perangkat & Firmware | Lutfi | ____________________ | ____ / ____ / 202__ |

---

## 2. Ringkasan Cepat Endpoint & Mesin Status microSD

Setiap permintaan ESP32 **wajib** memakai HTTPS + Root CA **ISRG Root X1** dan header (`MT-02`):

```http
Content-Type: application/json; charset=utf-8
X-Device-Code: SCALE-BANTUL-01
Authorization: Bearer <32-byte-hex-secret>
```

| Endpoint | Fungsi Utama | Field Kunci Permintaan |
|---|---|---|
| `POST /api/v1/device/poll` | Heartbeat + jumlah antrean + cek permintaan pindai (`2,5 s`) | `firmware_version`, `scale_state`, `queued_pass_count`, `device_time` |
| `POST /api/v1/device/scan-requests/{requestId}/ack` | Akui permintaan `waiting` → `ready` atau `busy` | `status` (`"ready"` \| `"busy"`) |
| `POST /api/v1/device/scan-requests/{requestId}/result` | Kirim hasil tag RFID saat `ready` & `< scan_expires_at` | `scanned_tag` |
| `POST /api/v1/device/passes` | Unggah 1 lintasan lengkap (`samples` atau `samples_compact`) | `contract_version`, `pass_id`, `batch_id?`, `batch_opened_at?`, `original_tag`, `measured_at` (`== sampled_at` dari `window_end_no`), `clock_status`, `first_sample_no`, `last_sample_no`, `window_start_no`, `window_end_no`, `local_weight_kg`, `rule_version`, `raw_unit`, `sample_base_at` + `samples_compact` |

| HTTP Status dari `POST /device/passes` | Kode / `storage_state` | Aksi Wajib Firmware pada `/queue/` |
|---|---|---|
| `200 OK` / `201 Created` | `"stored"` + `pass_id` cocok + `receipt_id` ada | **Hapus** file dari `/queue/` (tetap hapus meski `decision.outcome != "official"`). Lanjut ke file FIFO berikutnya. |
| `409 Conflict` | `"conflict"` (`PASS_PAYLOAD_CONFLICT`, `receipt_id: null`) | **Jangan hapus.** Pindahkan ke `/quarantine/` + tulis `.err`, lalu **lanjut** ke file berikutnya (`UP-03`/`TB-06`). |
| `400` / `422` | `VALIDATION_ERROR` | **Jangan ulang terus.** Pindahkan ke `/quarantine/` + tulis `.err`, lalu **lanjut** ke file berikutnya. |
| `401` / `403` | `DEVICE_UNAUTHORIZED` | **Simpan** di `/queue/`, jeda loop unggah, tampilkan indikator kesalahan kredensial untuk operator. |
| `429` / `5xx` / Timeout / Jaringan putus / Receipt tak valid | Gagal sementara | **Simpan** di kepala `/queue/`, ulangi dengan *exponential backoff* (`2 s → 5 s → 10 s → 30 s` maks). |

> **Aturan penting `measured_at`:** `measured_at` **wajib tepat sama** dengan `sampled_at` milik sampel `sample_no = window_end_no`. Pada format `samples_compact`, pastikan `sample_base_at + offset_ms(window_end_no) == measured_at` hingga milidetik.

---

## 3. Referensi Sketch ESP32 (Arduino / PlatformIO C++)

Sketch ini mendemonstrasikan:
1. Pinning sertifikat asli **ISRG Root X1** (`WiFiClientSecure::setCACert`, **tanpa** `setInsecure()`).
2. Header `X-Device-Code` dan `Authorization: Bearer` (rahasia tidak dicetak ke `Serial`).
3. Loop `POST /api/v1/device/poll` setiap `2,5 s`, `ack` (`ready` / `busy`), `result`, serta pembatalan lokal bila `active_scan_request` berubah menjadi `null` atau `request_id` lain (`TG-03`).
4. Unggah `POST /api/v1/device/passes` memakai `samples_compact` pada laju `10 Hz`.
5. Mesin status FIFO microSD `/queue/` → `/quarantine/` yang tahan *restart* (`TB-06`).

### 3.1 `platformio.ini`

```ini
[env:esp32dev]
platform = espressif32
board = esp32dev
framework = arduino
monitor_speed = 115200
lib_deps =
  bblanchon/ArduinoJson@^7.2.0
```

> Pustaka bawaan framework ESP32 Arduino yang digunakan: `WiFi.h`, `WiFiClientSecure.h`, `HTTPClient.h`, `SD.h`, `SPI.h`, dan `time.h`.

### 3.2 `include/secrets.h` (WAJIB masukkan ke `.gitignore`)

```cpp
#pragma once

#define WIFI_SSID        "NAMA_WIFI_KANDANG"
#define WIFI_PASSWORD    "PASSWORD_WIFI_KANDANG"

#define API_BASE_URL     "https://api-domba.example.id/api/v1"
#define DEVICE_CODE      "SCALE-BANTUL-01"
#define DEVICE_SECRET    "GANTI_DENGAN_64_HEX_DARI_PROVISIONING"

#define FIRMWARE_VERSION "0.1.0"
#define RULE_VERSION     "ma5-sd0.15-w20-cal20261215"
```

### 3.3 `src/main.cpp`

```cpp
#include <Arduino.h>
#include <WiFi.h>
#include <WiFiClientSecure.h>
#include <HTTPClient.h>
#include <ArduinoJson.h>
#include <SD.h>
#include <SPI.h>
#include <time.h>
#include <sys/time.h>

#include "secrets.h"

// =============================================================================
// 1. Konfigurasi Pin & Konstanta Protokol
// =============================================================================
static constexpr int SD_CS_PIN = 5;

static constexpr uint32_t POLL_INTERVAL_MS          = 2500;  // 2.5 s idle poll
static constexpr uint32_t HTTP_TIMEOUT_MS           = 10000;
static constexpr uint32_t BACKOFF_STEPS_MS[]        = {2000, 5000, 10000, 30000};
static constexpr size_t   BACKOFF_STEPS_COUNT       = 4;

static const char* QUEUE_DIR      = "/queue";
static const char* QUARANTINE_DIR = "/quarantine";

// =============================================================================
// 2. Sertifikat Root CA Let's Encrypt: ISRG Root X1
//    Sumber resmi: https://letsencrypt.org/certs/isrgrootx1.pem
//    Subject: CN=ISRG Root X1, O=Internet Security Research Group, C=US
//    Valid until: 2035-06-04T11:04:38Z
//    SHA-1 Thumbprint: CABD2A79A1076A31F21D253635CB039D4329A5E8
// =============================================================================
static const char ISRG_ROOT_X1_PEM[] PROGMEM = R"EOF(
-----BEGIN CERTIFICATE-----
MIIFazCCA1OgAwIBAgIRAIIQz7DSQONZRGPgu2OCiwAwDQYJKoZIhvcNAQELBQAw
TzELMAkGA1UEBhMCVVMxKTAnBgNVBAoTIEludGVybmV0IFNlY3VyaXR5IFJlc2Vh
cmNoIEdyb3VwMRUwEwYDVQQDEwxJU1JHIFJvb3QgWDEwHhcNMTUwNjA0MTEwNDM4
WhcNMzUwNjA0MTEwNDM4WjBPMQswCQYDVQQGEwJVUzEpMCcGA1UEChMgSW50ZXJu
ZXQgU2VjdXJpdHkgUmVzZWFyY2ggR3JvdXAxFTATBgNVBAMTDElTUkcgUm9vdCBY
MTCCAiIwDQYJKoZIhvcNAQEBBQADggIPADCCAgoCggIBAK3oJHP0FDfzm54rVygc
h77ct984kIxuPOZXoHj3dcKi/vVqbvYATyjb3miGbESTtrFj/RQSa78f0uoxmyF+
0TM8ukj13Xnfs7j/EvEhmkvBioZxaUpmZmyPfjxwv60pIgbz5MDmgK7iS4+3mX6U
A5/TR5d8mUgjU+g4rk8Kb4Mu0UlXjIB0ttov0DiNewNwIRt18jA8+o+u3dpjq+sW
T8KOEUt+zwvo/7V3LvSye0rgTBIlDHCNAymg4VMk7BPZ7hm/ELNKjD+Jo2FR3qyH
B5T0Y3HsLuJvW5iB4YlcNHlsdu87kGJ55tukmi8mxdAQ4Q7e2RCOFvu396j3x+UC
B5iPNgiV5+I3lg02dZ77DnKxHZu8A/lJBdiB3QW0KtZB6awBdpUKD9jf1b0SHzUv
KBds0pjBqAlkd25HN7rOrFleaJ1/ctaJxQZBKT5ZPt0m9STJEadao0xAH0ahmbWn
OlFuhjuefXKnEgV4We0+UXgVCwOPjdAvBbI+e0ocS3MFEvzG6uBQE3xDk3SzynTn
jh8BCNAw1FtxNrQHusEwMFxIt4I7mKZ9YIqioymCzLq9gwQbooMDQaHWBfEbwrbw
qHyGO0aoSCqI3Haadr8faqU9GY/rOPNk3sgrDQoo//fb4hVC1CLQJ13hef4Y53CI
rU7m2Ys6xt0nUW7/vGT1M0NPAgMBAAGjQjBAMA4GA1UdDwEB/wQEAwIBBjAPBgNV
HRMBAf8EBTADAQH/MB0GA1UdDgQWBBR5tFnme7bl5AFzgAiIyBpY9umbbjANBgkq
hkiG9w0BAQsFAAOCAgEAVR9YqbyyqFDQDLHYGmkgJykIrGF1XIpu+ILlaS/V9lZL
ubhzEFnTIZd+50xx+7LSYK05qAvqFyFWhfFQDlnrzuBZ6brJFe+GnY+EgPbk6ZGQ
3BebYhtF8GaV0nxvwuo77x/Py9auJ/GpsMiu/X1+mvoiBOv/2X/qkSsisRcOj/KK
NFtY2PwByVS5uCbMiogziUwthDyC3+6WVwW6LLv3xLfHTjuCvjHIInNzktHCgKQ5
ORAzI4JMPJ+GslWYHb4phowim57iaztXOoJwTdwJx4nLCgdNbOhdjsnvzqvHu7Ur
TkXWStAmzOVyyghqpZXjFaH3pO3JLF+l+/+sKAIuvtd7u+Nxe5AW0wdeRlN8NwdC
jNPElpzVmbUq4JUagEiuTDkHzsxHpFKVK7q4+63SM1N95R1NbdWhscdCb+ZAJzVc
oyi3B43njTOQ5yOf+1CceWxG1bQVs5ZufpsMljq4Ui0/1lvh+wjChP4kqKOJ2qxq
4RgqsahDYVvTH9w7jXbyLeiNdd8XM2w9U/t7y0Ff/9yi0GE44Za4rF2LN9d11TPA
mRGunUHBcnWEvgJBQl9nJEiU0Zsnvgc/ubhPgXRR4Xq37Z0j4r7g1SgEEzwxA57d
emyPxgcYxn/eR44/KJ4EBs+lVDR3veyJm+kXQ99b21/+jh5Xos1AnX5iItreGCc=
-----END CERTIFICATE-----
)EOF";

// =============================================================================
// 3. State Global Perangkat
// =============================================================================
enum class DeviceMode {
  IDLE,
  WEIGHING,
  SCANNING
};

static DeviceMode gMode             = DeviceMode::IDLE;
static String     gActiveRequestId  = "";
static bool       gSdReady          = false;
static bool       gSdWriteError     = false;
static bool       gAuthPaused       = false;
static size_t     gBackoffIdx       = 0;
static uint32_t   gNextPollMs       = 0;
static uint32_t   gNextUploadMs     = 0;
static bool       gClockTrusted     = false; // Ganti dengan cek OSF DS3231 + sync NTP/server_time

// =============================================================================
// 4. Utilitas Waktu ISO-8601 UTC
// =============================================================================
String formatIsoUtc(time_t sec, uint32_t ms) {
  struct tm utcTm;
  gmtime_r(&sec, &utcTm);
  char buf[32];
  snprintf(
      buf,
      sizeof(buf),
      "%04d-%02d-%02dT%02d:%02d:%02d.%03luZ",
      utcTm.tm_year + 1900,
      utcTm.tm_mon + 1,
      utcTm.tm_mday,
      utcTm.tm_hour,
      utcTm.tm_min,
      utcTm.tm_sec,
      static_cast<unsigned long>(ms % 1000));
  return String(buf);
}

String nowIsoUtc() {
  struct timeval tv;
  gettimeofday(&tv, nullptr);
  return formatIsoUtc(tv.tv_sec, static_cast<uint32_t>(tv.tv_usec / 1000));
}

String addMsIsoUtc(time_t baseSec, uint32_t baseMs, uint32_t offsetMs) {
  uint64_t totalMs = static_cast<uint64_t>(baseSec) * 1000ULL + baseMs + offsetMs;
  return formatIsoUtc(static_cast<time_t>(totalMs / 1000ULL),
                      static_cast<uint32_t>(totalMs % 1000ULL));
}

// =============================================================================
// 5. Helper HTTPS Terautentikasi (Root CA Pinned, Tanpa Log Rahasia)
// =============================================================================
struct HttpResult {
  int    statusCode; // < 0 berarti error transport/timeout
  String body;
};

HttpResult postJsonSecure(const String& path, const String& jsonPayload) {
  HttpResult res{-1, ""};
  if (WiFi.status() != WL_CONNECTED) {
    return res;
  }

  WiFiClientSecure client;
  client.setCACert(ISRG_ROOT_X1_PEM); // WAJIB validasi TLS Root CA (MT-02)

  HTTPClient https;
  String url = String(API_BASE_URL) + path;
  if (!https.begin(client, url)) {
    return res;
  }

  https.setTimeout(HTTP_TIMEOUT_MS);
  https.addHeader("Content-Type", "application/json; charset=utf-8");
  https.addHeader("X-Device-Code", DEVICE_CODE);
  https.addHeader("Authorization", String("Bearer ") + DEVICE_SECRET);

  res.statusCode = https.POST(jsonPayload);
  if (res.statusCode > 0) {
    res.body = https.getString();
  }
  https.end();
  return res;
}

// =============================================================================
// 6. Manajemen microSD: /queue/ -> /quarantine/ (Strict FIFO, TB-06)
// =============================================================================
bool ensureSdDirs() {
  if (!SD.begin(SD_CS_PIN)) {
    gSdReady = false;
    gSdWriteError = true;
    Serial.println("[SD] GAGAL init microSD!");
    return false;
  }
  if (!SD.exists(QUEUE_DIR) && !SD.mkdir(QUEUE_DIR)) {
    gSdWriteError = true;
    return false;
  }
  if (!SD.exists(QUARANTINE_DIR) && !SD.mkdir(QUARANTINE_DIR)) {
    gSdWriteError = true;
    return false;
  }
  gSdReady = true;
  gSdWriteError = false;
  return true;
}

int countQueuedPasses() {
  if (!gSdReady) return 0;
  File dir = SD.open(QUEUE_DIR);
  if (!dir || !dir.isDirectory()) return 0;

  int count = 0;
  while (File entry = dir.openNextFile()) {
    if (!entry.isDirectory()) {
      String name = entry.name();
      if (name.endsWith(".json")) {
        count++;
      }
    }
    entry.close();
  }
  dir.close();
  return count;
}

// Ambil berkas .json paling awal secara leksikografis (<epoch_ms>_<pass_id>.json)
String getOldestQueuedFile() {
  if (!gSdReady) return "";
  File dir = SD.open(QUEUE_DIR);
  if (!dir || !dir.isDirectory()) return "";

  String oldest = "";
  while (File entry = dir.openNextFile()) {
    if (!entry.isDirectory()) {
      String name = entry.name();
      int slash = name.lastIndexOf('/');
      String baseName = (slash >= 0) ? name.substring(slash + 1) : name;
      if (baseName.endsWith(".json")) {
        if (oldest.isEmpty() || baseName < oldest) {
          oldest = baseName;
        }
      }
    }
    entry.close();
  }
  dir.close();
  return oldest;
}

bool moveToQuarantine(const String& baseName, int httpCode, const String& serverBody) {
  String srcPath = String(QUEUE_DIR) + "/" + baseName;
  String dstPath = String(QUARANTINE_DIR) + "/" + baseName;
  String errPath = dstPath + ".err";

  if (SD.exists(dstPath)) {
    SD.remove(dstPath);
  }
  if (!SD.rename(srcPath, dstPath)) {
    gSdWriteError = true;
    Serial.printf("[SD] GAGAL memindahkan %s ke /quarantine/\n", baseName.c_str());
    return false;
  }

  File errFile = SD.open(errPath, FILE_WRITE);
  if (errFile) {
    errFile.printf("http=%d\nat=%s\nbody=%s\n",
                   httpCode, nowIsoUtc().c_str(), serverBody.c_str());
    errFile.close();
  } else {
    gSdWriteError = true;
  }
  Serial.printf("[QUEUE] Dikarantina (%d): %s\n", httpCode, dstPath.c_str());
  return true;
}

// Simpan lintasan baru ke /queue/ memakai nama file deterministik FIFO
bool enqueueCompactPass(
    const char* passId,
    const char* originalTag,
    time_t baseSec,
    uint32_t baseMs,
    const float* rawValuesKg10Hz,
    int sampleCount,
    int windowStartNo,
    int windowEndNo,
    float localWeightKg) {
  if (!gSdReady || sampleCount <= 0) {
    gSdWriteError = true;
    return false;
  }
  // Kontrak: sample_no mulai dari 1, 10 Hz => offset_ms = (sample_no - 1) * 100
  const int firstSampleNo = 1;
  const int lastSampleNo  = sampleCount;
  if (windowStartNo < firstSampleNo || windowEndNo < windowStartNo || windowEndNo > lastSampleNo) {
    return false;
  }

  const uint32_t windowEndOffsetMs = static_cast<uint32_t>(windowEndNo - 1) * 100U;
  const String sampleBaseAt = formatIsoUtc(baseSec, baseMs);
  const String measuredAt   = addMsIsoUtc(baseSec, baseMs, windowEndOffsetMs);

  JsonDocument doc;
  doc["contract_version"] = "1.0";
  doc["pass_id"]          = passId;
  doc["original_tag"]     = originalTag;
  doc["measured_at"]      = measuredAt; // WAJIB == sampled_at(window_end_no)
  doc["clock_status"]     = gClockTrusted ? "trusted" : "uncertain";
  doc["first_sample_no"]  = firstSampleNo;
  doc["last_sample_no"]   = lastSampleNo;
  doc["window_start_no"]  = windowStartNo;
  doc["window_end_no"]    = windowEndNo;
  doc["local_weight_kg"]  = serialized(String(localWeightKg, 2));
  doc["rule_version"]     = RULE_VERSION;
  doc["raw_unit"]         = "kg";
  doc["sample_base_at"]   = sampleBaseAt;

  JsonArray compact = doc["samples_compact"].to<JsonArray>();
  for (int i = 0; i < sampleCount; i++) {
    JsonArray tup = compact.add<JsonArray>();
    tup.add(i + 1);                                  // sample_no
    tup.add(static_cast<uint32_t>(i) * 100U);        // offset_ms_from_base (10 Hz)
    tup.add(serialized(String(rawValuesKg10Hz[i], 2))); // raw_value
  }

  char fileName[96];
  uint64_t epochMs = static_cast<uint64_t>(baseSec) * 1000ULL + baseMs;
  snprintf(fileName, sizeof(fileName), "%013llu_%s.json",
           static_cast<unsigned long long>(epochMs), passId);

  String tmpPath = String(QUEUE_DIR) + "/" + fileName + ".tmp";
  String finalPath = String(QUEUE_DIR) + "/" + fileName;

  File f = SD.open(tmpPath, FILE_WRITE);
  if (!f) {
    gSdWriteError = true;
    Serial.println("[SD] GAGAL membuka berkas .tmp!");
    return false;
  }
  size_t written = serializeJson(doc, f);
  f.flush();
  f.close();
  if (written == 0 || !SD.rename(tmpPath, finalPath)) {
    gSdWriteError = true;
    SD.remove(tmpPath);
    Serial.println("[SD] GAGAL menulis/rename lintasan ke /queue/!");
    return false;
  }
  Serial.printf("[QUEUE] Tersimpan FIFO: %s (%u bytes)\n", finalPath.c_str(), static_cast<unsigned>(written));
  return true;
}

void processFifoUpload() {
  if (!gSdReady || gAuthPaused || millis() < gNextUploadMs) {
    return;
  }

  String baseName = getOldestQueuedFile();
  if (baseName.isEmpty()) {
    gBackoffIdx = 0;
    return;
  }

  String fullPath = String(QUEUE_DIR) + "/" + baseName;
  File f = SD.open(fullPath, FILE_READ);
  if (!f) {
    gSdWriteError = true;
    gNextUploadMs = millis() + BACKOFF_STEPS_MS[gBackoffIdx];
    return;
  }
  String payload = f.readString();
  f.close();

  // Baca pass_id lokal untuk memverifikasi receipt_id pada respons 200/201
  JsonDocument localDoc;
  if (deserializeJson(localDoc, payload) != DeserializationError::Ok ||
      !localDoc["pass_id"].is<const char*>()) {
    moveToQuarantine(baseName, 0, "Corrupt local JSON in /queue/");
    gBackoffIdx = 0;
    gNextUploadMs = millis() + 200;
    return;
  }
  String expectedPassId = localDoc["pass_id"].as<const char*>();

  HttpResult res = postJsonSecure("/device/passes", payload);
  Serial.printf("[UPLOAD] %s -> HTTP %d\n", baseName.c_str(), res.statusCode);

  if (res.statusCode == 200 || res.statusCode == 201) {
    JsonDocument respDoc;
    DeserializationError err = deserializeJson(respDoc, res.body);
    const char* storageState = respDoc["storage_state"] | "";
    const char* respPassId   = respDoc["pass_id"] | "";
    const char* receiptId    = respDoc["receipt_id"] | "";

    if (err == DeserializationError::Ok &&
        strcmp(storageState, "stored") == 0 &&
        expectedPassId == respPassId &&
        strlen(receiptId) > 0) {
      // HANYA hapus dari /queue/ setelah bukti simpan terverifikasi (UP-04/TB-06)
      if (SD.remove(fullPath)) {
        Serial.printf("[UPLOAD] Terhapus setelah receipt=%s\n", receiptId);
        gBackoffIdx = 0;
        gNextUploadMs = millis() + 200; // Segera lanjut ke berkas FIFO berikutnya
      } else {
        gSdWriteError = true;
        gNextUploadMs = millis() + BACKOFF_STEPS_MS[0];
      }
      return;
    }
    // Respons 2xx tidak memiliki receipt valid -> jangan hapus, ulangi dengan backoff
  } else if (res.statusCode == 409 || res.statusCode == 400 || res.statusCode == 422) {
    // Penolakan permanen -> karantina agar antrean FIFO tidak macet (TB-06/U-10)
    moveToQuarantine(baseName, res.statusCode, res.body);
    gBackoffIdx = 0;
    gNextUploadMs = millis() + 200;
    return;
  } else if (res.statusCode == 401 || res.statusCode == 403) {
    // Masalah kredensial perangkat -> hentikan loop unggah, JANGAN hapus antrean
    gAuthPaused = true;
    Serial.println("[AUTH] Perangkat ditolak (401/403). Periksa DEVICE_CODE/DEVICE_SECRET.");
    return;
  }

  // 429 / 5xx / timeout / receipt korup -> pertahankan di kepala /queue/, exponential backoff
  uint32_t delayMs = BACKOFF_STEPS_MS[gBackoffIdx];
  if (gBackoffIdx + 1 < BACKOFF_STEPS_COUNT) {
    gBackoffIdx++;
  }
  gNextUploadMs = millis() + delayMs;
}

// =============================================================================
// 7. Handler Scan Request: poll, ack (ready/busy), result (TG-02, TG-03)
// =============================================================================
void sendScanAck(const String& requestId, const char* status) {
  JsonDocument doc;
  doc["status"] = status; // "ready" atau "busy"
  String payload;
  serializeJson(doc, payload);

  String path = "/device/scan-requests/" + requestId + "/ack";
  HttpResult res = postJsonSecure(path, payload);
  Serial.printf("[SCAN ACK] %s status=%s -> HTTP %d\n", requestId.c_str(), status, res.statusCode);

  if (res.statusCode == 200 && strcmp(status, "ready") == 0) {
    gMode = DeviceMode::SCANNING;
    gActiveRequestId = requestId;
  } else if (res.statusCode == 409) {
    // REQUEST_NOT_ACTIVE -> kembali ke mode penimbangan default
    gMode = DeviceMode::IDLE;
    gActiveRequestId = "";
  }
}

void sendScanResult(const String& requestId, const String& scannedTag) {
  JsonDocument doc;
  doc["scanned_tag"] = scannedTag;
  String payload;
  serializeJson(doc, payload);

  String path = "/device/scan-requests/" + requestId + "/result";
  HttpResult res = postJsonSecure(path, payload);
  Serial.printf("[SCAN RESULT] %s tag=%s -> HTTP %d\n",
                requestId.c_str(), scannedTag.c_str(), res.statusCode);

  // Baik 200 maupun 409 (REQUEST_EXPIRED/REQUEST_CANCELLED), kembali ke mode timbang default
  gMode = DeviceMode::IDLE;
  gActiveRequestId = "";
}

const char* scaleStateString() {
  switch (gMode) {
    case DeviceMode::WEIGHING: return "weighing";
    case DeviceMode::SCANNING: return "scanning";
    default:                   return "idle";
  }
}

void pollServer() {
  if (millis() < gNextPollMs) {
    return;
  }
  gNextPollMs = millis() + POLL_INTERVAL_MS;

  JsonDocument reqDoc;
  reqDoc["firmware_version"]  = FIRMWARE_VERSION;
  reqDoc["scale_state"]       = scaleStateString();
  reqDoc["queued_pass_count"] = countQueuedPasses();
  reqDoc["device_time"]       = nowIsoUtc();

  String payload;
  serializeJson(reqDoc, payload);

  HttpResult res = postJsonSecure("/device/poll", payload);
  if (res.statusCode != 200) {
    if (res.statusCode == 401 || res.statusCode == 403) {
      gAuthPaused = true;
    }
    return;
  }

  JsonDocument respDoc;
  if (deserializeJson(respDoc, res.body) != DeserializationError::Ok) {
    return;
  }

  JsonVariant activeReq = respDoc["active_scan_request"];
  if (activeReq.isNull()) {
    // Jika sedang mode pindai lalu permintaan hilang/dibatalkan/kedaluwarsa -> keluar segera (TG-03)
    if (gMode == DeviceMode::SCANNING) {
      Serial.println("[SCAN] Dibatalkan/kedaluwarsa oleh server -> kembali ke mode timbang.");
      gMode = DeviceMode::IDLE;
      gActiveRequestId = "";
    }
    return;
  }

  String reqId = activeReq["request_id"] | "";
  String state = activeReq["state"] | "";

  if (gMode == DeviceMode::SCANNING && reqId != gActiveRequestId) {
    Serial.println("[SCAN] request_id berganti -> keluar dari sesi pindai lama.");
    gMode = DeviceMode::IDLE;
    gActiveRequestId = "";
  }

  if (state == "waiting") {
    if (gMode == DeviceMode::WEIGHING) {
      sendScanAck(reqId, "busy");
    } else if (gMode == DeviceMode::IDLE) {
      sendScanAck(reqId, "ready");
    }
  }
}

// =============================================================================
// 8. Setup & Loop
// =============================================================================
void setup() {
  Serial.begin(115200);
  delay(200);

  ensureSdDirs();

  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.print("[WIFI] Menghubungkan");
  uint32_t startMs = millis();
  while (WiFi.status() != WL_CONNECTED && millis() - startMs < 15000) {
    delay(500);
    Serial.print('.');
  }
  Serial.println();

  if (WiFi.status() == WL_CONNECTED) {
    configTime(0, 0, "pool.ntp.org", "time.google.com");
    struct tm timeInfo;
    if (getLocalTime(&timeInfo, 10000)) {
      gClockTrusted = true; // Produksi: wajib cek juga bit OSF DS3231 == 0
      Serial.printf("[TIME] Tersinkron UTC: %s\n", nowIsoUtc().c_str());
    }
  }
}

void loop() {
  // 1) Polling permintaan pindai & kirim heartbeat setiap 2.5 s
  pollServer();

  // 2) Unggah antrean microSD FIFO (non-blocking backoff)
  processFifoUpload();

  // 3) Hook integrasi pembaca WL-134 (134.2 kHz) saat gMode == DeviceMode::SCANNING:
  //    if (gMode == DeviceMode::SCANNING && wl134ReadSingleTag(tagCode)) {
  //      sendScanResult(gActiveRequestId, tagCode);
  //    }

  // 4) Hook integrasi Core 1 (HX711 + E3Z-T81 + DS3231 + LCD 20x4):
  //    saat jendela stabil 2 s (20 sampel @ 10 Hz) diterima, panggil enqueueCompactPass(...)

  delay(20);
}
```

### 3.4 Catatan Integrasi Hardware Lutfi
1. **Jangan cetak `DEVICE_SECRET` ke Serial** atau menyimpannya pada berkas uji/observasi (`MT-02`).
2. **`gClockTrusted`:** Hubungkan dengan bit **OSF (Oscillator Stop Flag)** pada DS3231 + verifikasi selisih waktu terhadap `server_time` dari respons `/device/poll` (dan/atau NTP) sesuai parameter #4 pada tabel persetujuan.
3. **Dual-core ESP32:** Jalankan akuisisi HX711/IR/RFID/LCD di Core 1 dan `pollServer()` + `processFifoUpload()` di Core 0 dengan proteksi mutex saat menulis/membaca kartu microSD.
4. **Umpan balik kegagalan microSD (`TB-06`):** Jika `gSdWriteError == true`, nyalakan indikator error pada LCD $20\times4$ / LED / buzzer agar peternak mengetahui data belum aman tersimpan.
5. **Validasi TLS di jaringan kandang:** Uji dulu terhadap URL produksi AWS (yang sudah terverifikasi `ISRG Root X1` lewat `openssl s_client`).
