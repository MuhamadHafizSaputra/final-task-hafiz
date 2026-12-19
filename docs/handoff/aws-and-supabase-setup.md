# Panduan Setup AWS EC2 & Supabase Cloud (`v1.0`)

- **Cakupan:** Deployment produksi *backend* Next.js API + Caddy HTTPS otomatis (**Let's Encrypt / ISRG Root X1**) di AWS EC2 Ubuntu, serta basis data privat **Supabase Cloud PostgreSQL (`sheep_recording`)**.
- **Berkas deployment terkait:** `D:\University-Hub\Sheep-Recording-App\deploy\aws\` (`docker-compose.prod.yml`, `Caddyfile`, `.env.prod.example`) dan `D:\University-Hub\Sheep-Recording-App\backend\Dockerfile`.
- **Rujukan kontrak & skema:** [api-contract.md](../system-design/api-contract.md) · [schema.sql](../system-design/sheep-recording/schema.sql) · [SRS MT-01/MT-02](../requirements/srs-penimbangan-domba.tex).
- **Status:** Panduan operasional. Keputusan nama domain, region AWS/Supabase, dan spesifikasi instance masih **`[ ] Menunggu Konfirmasi`**.

---

## Ringkasan Arsitektur Produksi

```text
Aplikasi Seluler (Expo / JWT Supabase) ──┐
                                         ├── HTTPS (443, ISRG Root X1) ──▶ AWS EC2: Caddy ──▶ backend (Next.js :3000)
Timbangan ESP32 (X-Device-Code + Bearer) ┘                                                          │
                                                                                                    ▼
                                                                             Supabase Cloud PostgreSQL
                                                                             (skema privat: sheep_recording)
                                                                             [TIDAK diekspos di PostgREST]
```

> **Catatan kapasitas:** Polling ESP32 tiap `2–3 s` menghasilkan sekitar `1.200–1.800` permintaan/jam per unit timbangan. Layanan *always-on* di AWS EC2 menghindari *cold start* dan batas pemanggilan *serverless*.

---

## Daftar Periksa Keputusan Sebelum Setup

- [ ] **Domain API (`API_DOMAIN`):** `[ ] Menunggu Konfirmasi` (contoh: `api-domba.domain-anda.id`)
- [ ] **Region AWS EC2 & spesifikasi instance:** `[ ] Menunggu Konfirmasi` (opsi awal: `ap-southeast-1` / Singapura untuk latensi rendah ke Yogyakarta, Ubuntu 24.04 LTS / 22.04 LTS, mis. `t3.small` atau `t3.micro` + swap 2 GB)
- [ ] **Region Supabase Cloud:** `[ ] Menunggu Konfirmasi` (opsi: `ap-southeast-1` / Singapura agar sejajar dengan EC2)
- [ ] **Email Let's Encrypt / ACME (opsional):** `[ ] Menunggu Konfirmasi`

---

## Bagian 1 — Provisioning AWS EC2 Ubuntu

### 1.1 Buat Instance & Elastic IP (Opsional namun Disarankan)
1. Buka AWS Console → **EC2 → Launch Instance**.
2. Pilih AMI **Ubuntu Server 24.04 LTS** (64-bit x86 atau ARM sesuai pilihan).
3. Pilih tipe instance (mis. `t3.small` / `t3.micro` — `[ ] Menunggu Konfirmasi`), ukuran penyimpanan minimal `20 GB gp3` agar image Docker dan log aman.
4. Buat atau pilih *Key Pair* (`.pem`) untuk akses SSH.
5. Disarankan mengalokasikan **Elastic IP** dan mengaitkannya ke instance agar alamat IP tidak berubah saat *stop/start*.

### 1.2 Konfigurasi Security Group (Inbound Rules)

| Type | Protocol | Port Range | Source | Alasan |
|---|---|---|---|---|
| SSH | TCP | `22` | `<IP-Publik-Operator>/32` *(batasi, hindari `0.0.0.0/0`)* | Akses administrasi server |
| HTTP | TCP | `80` | `0.0.0.0/0` *(dan `::/0` bila IPv6)* | Validasi Let's Encrypt ACME HTTP-01 & redirect ke HTTPS |
| HTTPS | TCP | `443` | `0.0.0.0/0` *(dan `::/0` bila IPv6)* | Trafik produksi aplikasi seluler & ESP32 |
| HTTP/3 (opsional) | UDP | `443` | `0.0.0.0/0` *(dan `::/0` bila IPv6)* | Sesuai port mapping `443:443/udp` pada `docker-compose.prod.yml` |

- **Jangan** membuka port `3000` (Next.js internal) maupun `5432`/`6543` ke publik di Security Group.
- Pastikan **Outbound Rules** mengizinkan HTTPS (`443`) dan koneksi pooler PostgreSQL ke Supabase (`5432`/`6543`).

### 1.3 Instalasi Docker Engine & Docker Compose Plugin
Masuk ke EC2 melalui SSH:

```bash
ssh -i /path/to/key.pem ubuntu@<EC2_PUBLIC_IP>
```

Jalankan instalasi resmi Docker:

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg

sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

sudo usermod -aG docker "$USER"
```

Keluar lalu SSH kembali agar grup `docker` aktif, kemudian verifikasi:

```bash
docker version
docker compose version
```

*(Opsional bila menggunakan `t3.micro` dengan RAM 1 GB, tambahkan swap 2 GB sebelum `docker compose build`:)*

```bash
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

---

## Bagian 2 — DNS A-Record

1. Pada panel DNS domain Anda, buat record:
   - **Type:** `A`
   - **Name:** subdomain API (mis. `api-domba`)
   - **Value:** `<EC2_PUBLIC_IP>` (atau Elastic IP)
   - **TTL:** `300` detik (mempercepat propagasi awal)
   - **Catatan Cloudflare:** Jika memakai Cloudflare, matikan mode proxy (*DNS only* / awan abu-abu) agar sertifikat langsung berasal dari Let's Encrypt (**ISRG Root X1**) yang dipin pada ESP32.
2. Verifikasi propagasi sebelum menjalankan Caddy:

```bash
dig +short <API_DOMAIN> A
```

Pastikan keluaran tepat sama dengan `<EC2_PUBLIC_IP>`.

---

## Bagian 3 — Setup Supabase Cloud & Keamanan Skema Privat

### 3.1 Buat Proyek Supabase
1. Buat proyek baru di [Supabase Dashboard](https://supabase.com/dashboard).
2. Pilih region (rekomendasi `[ ] Menunggu Konfirmasi`: `ap-southeast-1` / Singapura).
3. Simpan password database secara aman di *password manager* (jangan commit ke Git).

### 3.2 Pastikan `sheep_recording` TIDAK Diekspos ke PostgREST
Skema [schema.sql](../system-design/sheep-recording/schema.sql) baris 815–830 sudah mencabut seluruh izin `PUBLIC`, `anon`, dan `authenticated`. Verifikasi kembali di dashboard Supabase:

1. Buka **Settings → API** (atau **Integrations → Data API** pada antarmuka terbaru).
2. Periksa daftar **Exposed schemas**.
3. Pastikan hanya skema default (mis. `public`) yang terdaftar; **`sheep_recording` TIDAK BOLEH muncul** di **Exposed schemas**.
4. Semua akses dari ponsel dan ESP32 wajib melewati API Next.js (`AUTH_MODE=supabase`).

### 3.3 Catatan Pemilihan Connection String (`DATABASE_URL`)

Supabase menyediakan beberapa mode koneksi. Pahami perbedaannya sebelum mengisi `.env`:

| Mode | Port | Karakteristik & Kesesuaian untuk Proyek Ini |
|---|---|---|
| **Session Pooler** *(Disarankan)* | `5432` | IPv4-compatible; mempertahankan koneksi PostgreSQL per klien backend; aman untuk `npm run db:migrate`, transaksi `READ COMMITTED`, `SET LOCAL search_path`, serta `pg_advisory_xact_lock` dan `FOR NO KEY UPDATE`. Cocok untuk server AWS *always-on* dengan pool `pg` terbatas (mis. `max: 5–10`). |
| **Transaction Pooler (PgBouncer)** | `6543` | IPv4-compatible; cocok jika jumlah instance backend banyak/skalabilitas tinggi. Karena proyek memakai transaksi eksplisit `BEGIN ... COMMIT` (di mana `SET LOCAL` dan `pg_advisory_xact_lock` berlaku per transaksi), pastikan aplikasi **tidak** memakai `SET` di luar transaksi maupun *named prepared statements* lintas transaksi. Jangan gunakan untuk menjalankan `npm run db:migrate` (pakai Session Pooler untuk migrasi). |
| **Direct Connection** | `5432` | Hanya IPv6 pada proyek Supabase baru kecuali *IPv4 add-on* diaktifkan. Umumnya gagal dari jaringan IPv4 EC2 default tanpa IPv6. |

> Gunakan SSL (`?sslmode=require`) pada connection string produksi bila diperlukan driver/host.

### 3.4 Catat Kredensial Supabase Auth
Dari **Settings → API** di Supabase Dashboard, catat:
- `SUPABASE_URL` (`https://<project-ref>.supabase.co`)
- `SUPABASE_ANON_KEY` (dipakai backend saat verifikasi token pengguna dan juga dipakai aplikasi Expo produksi)
- `SUPABASE_SERVICE_ROLE_KEY` (**hanya** disimpan di backend AWS; **jangan pernah** dimasukkan ke aplikasi Expo atau ESP32)

### 3.5 Jalankan Migrasi Skema (`0001_init.sql`)
Dari mesin lokal (atau container/EC2 yang memiliki Node.js & akses repo `Sheep-Recording-App`), gunakan **Session Pooler** URI:

```powershell
# PowerShell (Windows lokal)
cd "D:\University-Hub\Sheep-Recording-App"
$env:DATABASE_URL="postgresql://postgres.<project-ref>:<DB_PASSWORD>@aws-0-<region>.pooler.supabase.com:5432/postgres?sslmode=require"
npm run db:migrate
```

*(Atau dengan `psql` langsung terhadap `database/migrations/0001_init.sql`.)*

> **Peringatan produksi:** **Jangan** menjalankan `npm run db:seed` atau `npm run db:reset` pada database Supabase produksi karena `db:seed` berisi akun dan rahasia uji (`test-scale-secret-01`) dan `db:reset` menjalankan `DROP SCHEMA sheep_recording CASCADE`.

Verifikasi tabel & pembatasan hak akses melalui SQL Editor Supabase:

```sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'sheep_recording'
ORDER BY table_name;

-- Pastikan tidak ada privilege untuk anon / authenticated
SELECT grantee, privilege_type, table_name
FROM information_schema.role_table_grants
WHERE table_schema = 'sheep_recording'
  AND grantee IN ('anon', 'authenticated', 'PUBLIC');
```

Kueri kedua harus mengembalikan **0 baris**.

### 3.6 Buat Akun Peternak, Farm, dan Keanggotaan Produksi
1. Di **Supabase Dashboard → Authentication → Users**, buat akun peternak/penguji (atau daftarkan melalui alur admin). Catat UUID `user.id` (`account_id`).
2. Sisipkan data peternakan dan keanggotaan di SQL Editor:

```sql
INSERT INTO sheep_recording.farms (name, time_zone)
VALUES ('Peternakan Mitra Bantul', 'Asia/Jakarta')
RETURNING farm_id;

-- Ganti <FARM_ID>, <SUPABASE_USER_UUID>, dan nama tampilan
INSERT INTO sheep_recording.farm_members (farm_id, account_id, display_name, role, enabled)
VALUES (
  '<FARM_ID>',
  '<SUPABASE_USER_UUID>',
  'Peternak Mitra',
  'farmer', -- atau 'tester' / 'admin'
  true
);
```

---

## Bagian 4 — Generate Device Secret ESP32 & Insert `sheep_recording.scales`

Sesuai [api-contract.md Bagian 2.1](../system-design/api-contract.md) dan `schema.sql` baris 173–188:
- Setiap perangkat mengirim header `X-Device-Code` dan `Authorization: Bearer <secret>`.
- Server menghitung `SHA-256(secret)` dan mencocokkannya ke `scales.api_key_hash` (`bytea`, wajib **32 byte**).
- **Rahasia mentah (`<secret>`) tidak boleh disimpan di Git, log server, serial output, atau `trial_observations` (`MT-02`).**

### 4.1 Generate Secret 32-byte Acak & Hash SHA-256

**Opsi A — Node.js (direkomendasikan, lintas platform):**

```bash
node -e "const c=require('crypto');const s=c.randomBytes(32).toString('hex');const h=c.createHash('sha256').update(s,'utf8').digest('hex');console.log('DEVICE_SECRET='+s);console.log('SHA256_HEX='+h);"
```

**Opsi B — OpenSSL (Ubuntu/EC2):**

```bash
SECRET=$(openssl rand -hex 32)
HASH=$(printf '%s' "$SECRET" | openssl dgst -sha256 -r | awk '{print $1}')
echo "DEVICE_SECRET=$SECRET"
echo "SHA256_HEX=$HASH"
```

Simpan `DEVICE_SECRET` hanya di *password manager* dan di konfigurasi rahasia perangkat ESP32 (mis. `include/secrets.h` yang **masuk `.gitignore`**).

### 4.2 Insert Baris Timbangan ke `sheep_recording.scales`
Gunakan nilai `SHA256_HEX` (64 karakter hex = 32 byte) — **jangan** memasukkan `DEVICE_SECRET` mentah ke SQL Editor agar tidak terekam di riwayat kueri:

```sql
INSERT INTO sheep_recording.scales (
  farm_id,
  device_code,
  display_name,
  api_key_hash,
  enabled
)
VALUES (
  '<FARM_ID>',
  'SCALE-BANTUL-01',
  'Timbangan Kandang Utama',
  decode('<SHA256_HEX_64_CHAR>', 'hex'),
  true
)
RETURNING scale_id, device_code, octet_length(api_key_hash) AS hash_bytes;
```

Pastikan `hash_bytes` bernilai `32`.

---

## Bagian 5 — Deploy Backend Next.js + Caddy di AWS EC2

### 5.1 Salin Repositori `Sheep-Recording-App` ke EC2
Contoh menggunakan Git atau `scp`:

```bash
cd ~
git clone <URL_REPO_SHEEP_RECORDING_APP> Sheep-Recording-App
cd ~/Sheep-Recording-App/deploy/aws
```

### 5.2 Siapkan Berkas Lingkungan (`.env.prod`)
Sesuai `docker-compose.prod.yml` (`env_file: .env.prod`), salin `.env.prod.example` ke `.env.prod` dan isi nilai produksi:

```bash
cp .env.prod.example .env.prod
nano .env.prod
```

Kunci lingkungan yang digunakan (persis seperti `.env.prod.example`):

```env
API_DOMAIN=api.example.com
ACME_EMAIL=admin@example.com
DATABASE_URL=postgresql://postgres.<project-ref>:<DB_PASSWORD>@aws-0-ap-southeast-1.pooler.supabase.com:5432/postgres?sslmode=require
AUTH_MODE=supabase
SUPABASE_URL=https://<project-ref>.supabase.co
SUPABASE_ANON_KEY=<your-supabase-anon-key>
SUPABASE_SERVICE_ROLE_KEY=<your-supabase-service-role-key>
CLOCK_MAX_FUTURE_SKEW_SEC=300
```

> Amankan izin berkas: `chmod 600 .env.prod`. Pastikan `.env.prod` tidak pernah ter-commit ke Git.

### 5.3 Jalankan Stack Docker Compose Produksi
Gunakan `--env-file .env.prod` agar substitusi `${API_DOMAIN}` dan `${ACME_EMAIL}` pada layanan `caddy` terbaca dari berkas yang sama:

```bash
cd ~/Sheep-Recording-App/deploy/aws
docker compose --env-file .env.prod -f docker-compose.prod.yml up -d --build
docker compose --env-file .env.prod -f docker-compose.prod.yml ps
docker compose --env-file .env.prod -f docker-compose.prod.yml logs -f caddy backend
```

Pastikan:
- Container `sheep-recording-backend` berstatus `healthy` pada port internal `3000`.
- Container `sheep-recording-caddy` mendengarkan port host `80/tcp`, `443/tcp`, dan `443/udp`, batas body `2MB`, memaksa `acme_ca https://acme-v02.api.letsencrypt.org/directory`, serta menghapus header `Authorization` dan `Cookie` pada `/var/log/caddy/access.log` (`MT-02`).
- Caddy otomatis memperoleh & memperbarui sertifikat Let's Encrypt ke volume persisten `caddy_data`.

---

## Bagian 6 — Verifikasi TLS (ISRG Root X1) & `/api/v1/health`

### 6.1 Verifikasi Rantai Sertifikat Let's Encrypt (`ISRG Root X1`)
Jalankan dari laptop/EC2:

```bash
openssl s_client -connect <API_DOMAIN>:443 -servername <API_DOMAIN> -showcerts </dev/null 2>/dev/null \
  | grep -E "subject=|issuer=|Verify return code"
```

Yang diharapkan:
- Rantai berakhir di **`ISRG Root X1`** (valid hingga `2035-06-04T11:04:38Z`).
- `Verify return code: 0 (ok)`.
- Jika muncul sertifikat *staging* / *self-signed* / error ACME, periksa log `caddy`, DNS A-record, dan Security Group port `80`/`443`.

### 6.2 Verifikasi Endpoint Kesehatan (`GET /api/v1/health`)

**Bash / curl:**

```bash
curl -i "https://<API_DOMAIN>/api/v1/health"
```

**PowerShell:**

```powershell
Invoke-RestMethod -Uri "https://<API_DOMAIN>/api/v1/health" -Method GET
```

Pastikan status HTTP **`200 OK`** dan koneksi database dilaporkan sehat (sesuai respons route `/api/v1/health` pada build `backend/`).

### 6.3 Uji Negatif Autentikasi Perangkat (`MT-02`)
Pastikan endpoint perangkat menolak kredensial tidak sah dengan `401`:

```bash
curl -i -X POST "https://<API_DOMAIN>/api/v1/device/poll" \
  -H "Content-Type: application/json" \
  -H "X-Device-Code: SCALE-BANTUL-01" \
  -H "Authorization: Bearer invalid-secret" \
  -d '{"firmware_version":"0.0.0","scale_state":"idle","queued_pass_count":0,"device_time":"2026-12-18T00:00:00.000Z"}'
```

Harus mengembalikan **`401 Unauthorized`**, dan pastikan string `invalid-secret` **tidak** muncul pada `docker compose --env-file .env.prod -f docker-compose.prod.yml logs caddy backend` maupun `/var/log/caddy/access.log` di dalam container `sheep-recording-caddy`.

---

## Bagian 7 — Checklist Penyelesaian

- [ ] EC2 Ubuntu berjalan dengan Elastic IP / IP publik stabil
- [ ] `.env.prod` sudah terisi (`API_DOMAIN`, `ACME_EMAIL`, `DATABASE_URL`, `AUTH_MODE=supabase`, kunci Supabase) dan tidak ter-commit
- [ ] Security Group hanya membuka `22` (dibatasi IP), `80/tcp`, `443/tcp` (dan opsional `443/udp`)
- [ ] DNS A-record mengarah langsung ke EC2 (tanpa proxy yang mengganti Root CA)
- [ ] Proyek Supabase aktif; `sheep_recording` **tidak** ada di **Exposed schemas**
- [ ] `npm run db:migrate` selesai tanpa error & query cek privilege `anon`/`authenticated`/`PUBLIC` = 0 baris
- [ ] `farms`, `farm_members`, dan `scales` produksi sudah diisi (tanpa rahasia di SQL/Git)
- [ ] `openssl s_client` mengembalikan `Verify return code: 0 (ok)` dengan rantai **ISRG Root X1**
- [ ] `GET https://<API_DOMAIN>/api/v1/health` mengembalikan `200 OK`
- [ ] Uji negatif `POST /api/v1/device/poll` mengembalikan `401 Unauthorized` tanpa kebocoran header `Authorization` di log
