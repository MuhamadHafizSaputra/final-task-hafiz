# Template Protokol Evaluasi Lapangan & Persetujuan (`tab:terbuka`)

- **Pihak yang menyepakati:** Hafiz (Aplikasi & Backend), Lutfi (Perangkat & Firmware), Dosen Pembimbing, dan Peternak Mitra (sesuai kolom penanggung jawab pada SRS `tab:terbuka`).
- **Dokumen rujukan:** [SRS `tab:terbuka`, `U-06`, `MT-06`, `PR-09`](../requirements/srs-penimbangan-domba.tex) · [schema.sql (`trial_observations`)](../system-design/sheep-recording/schema.sql) · [project-handoff-context.md](../project-handoff-context.md) · [template/proposal/main.tex](../../template/proposal/main.tex).
- **Status:** **Seluruh angka target, alat acuan, dan keputusan akhir di bawah ini belum ditetapkan** — setiap butir bertanda **`[ ] Menunggu Konfirmasi`**. Tidak ada metrik target atau hasil uji yang diasumsikan.

---

## 1. Lembar Penutupan Keputusan Terbuka (`SRS tab:terbuka`)

| Topik (`tab:terbuka`) | Keputusan & Bukti yang Diperlukan | Keputusan yang Disepakati | Penanggung Jawab | Status |
|---|---|---|---|---|
| **Deteksi lokal** | Validasi filter & aturan bobot stabil; verifikasi posisi kaki penuh di platform dengan gerbang (`U-06`); pesan perangkat jika domba keluar sebelum bobot akhir diperoleh. | Filter: `________` · Ambang: `________` · Pesan keluar awal: `________` | Hafiz & Lutfi | `[ ] Menunggu Konfirmasi` |
| **Umpan balik** | Pola lampu LED & buzzer (diterima vs belum stabil 10 s); durasi tampil bobot akhir di LCD $20\times4$; `ready_expires_at` / `scan_expires_at`; interval polling. | LED/buzzer: `________` · LCD hold: `___ s` · Poll: `___ s` · ready/scan: `___ / ___ s` | Hafiz, Lutfi & Peternak Mitra | `[ ] Menunggu Konfirmasi` |
| **Kontrak** | Format ID & versi kontrak; sumber waktu & toleransi skew; bukti simpan; autentikasi perangkat; pemicu rekonsiliasi; pemetaan tabel; kapasitas antrean & `/quarantine/`. | Lihat juga [lutfi-integration-pack.md](lutfi-integration-pack.md) (7 parameter) | Hafiz & Lutfi | `[ ] Menunggu Konfirmasi` |
| **Evaluasi** | Timbangan acuan, prosedur kalibrasi, ukuran sampel `n` & ulangan, target MAE, laju penerimaan, akurasi identitas, ulangan bebas duplikasi, dan latensi `MT-06`. | Diisi pada Bagian 2–4 di bawah | Hafiz, Lutfi, Peternak Mitra & Pembimbing | `[ ] Menunggu Konfirmasi` |
| **Cakupan lanjutan** | Fitur tambahan (website terpisah, preview langsung 1 Hz, ringkasan sesi), judul akhir Indonesia & Inggris, kriteria kebaruan, dan keputusan `PR-09`. | Diisi pada Bagian 6–7 di bawah | Hafiz & Pembimbing | `[ ] Menunggu Konfirmasi` |

---

## 2. Timbangan Acuan & Prosedur Kalibrasi

### 2.1 Spesifikasi Timbangan Acuan (`[ ] Menunggu Konfirmasi`)

| Atribut | Isian yang Disepakati |
|---|---|
| Merek / model timbangan acuan | ____________________________ |
| Kapasitas maksimum (kg) | ________ kg |
| Resolusi pembacaan (kg / g) | ________ kg (____ g) |
| Status sertifikasi / tera / pemeriksaan terakhir | ____________________________ |
| Pemilik / lokasi timbangan acuan | ____________________________ |

### 2.2 Beban Kalibrasi & Prosedur Kalibrasi (`[ ] Menunggu Konfirmasi`)

- **Beban uji standar yang digunakan (contoh titik rentang rendah, menengah, tinggi):** `________ kg`, `________ kg`, `________ kg` (pastikan berada pada rentang bobot domba yang diuji).
- **Versi aturan / kalibrasi yang dicatat pada `rule_version`:** `________________________`

**Langkah prosedur kalibrasi yang akan disepakati:**
- [ ] Tempatkan platform timbangan IoT (Youta + sel beban 300 kg + HX711) pada lantai datar dan stabil.
- [ ] Periksa titik nol (*zero check*) saat platform kosong; catat pembacaan awal sebelum beban diletakkan.
- [ ] Letakkan tiap beban uji standar secara bertahap (naik dan turun bila diperlukan), catat pembacaan lokal serta selisihnya terhadap nilai acuan.
- [ ] Lakukan verifikasi titik nol ulang setelah beban dilepas untuk memeriksa *drift*.
- [ ] Catat tanggal kalibrasi ke dalam string `rule_version` sebelum memulai pengambilan data uji.
- [ ] Simpan hasil kalibrasi bersama berkas log mentah sebagai bukti Lampiran Skripsi.

---

## 3. Rancangan Sampel `n`, Ulangan, dan Skenario Uji

*(Seluruh nilai diisi setelah disepakati dengan pembimbing dan Lutfi — `[ ] Menunggu Konfirmasi`.)*

| Parameter | Nilai Disepakati | Catatan |
|---|---|---|
| Jumlah ekor domba (`n`) | ________ ekor | *(Rujukan konteks: peternakan mitra Bantul memiliki ~80 ekor domba Garut)* |
| Kriteria / kelompok bobot domba | ________________ | Mis. anakan / remaja / dewasa |
| Jumlah ulangan timbang per ekor | ________ ulangan | |
| Skenario posisi penuh vs parsial (`U-06`) | ________ percobaan | Memeriksa apakah sistem menerima bobot saat belum seluruh kaki berada di platform |
| Skenario jaringan daring / luring / tunda (`U-14`) | ________ percobaan | Menggunakan konfigurasi kalibrasi, filter, urutan sampel, aturan, dan pembulatan yang sama |
| Penilai yang mencatat hasil acuan & posisi kaki | ________________ | |

---

## 4. Target Kuantitatif Evaluasi & `MT-06` (`[ ] Menunggu Konfirmasi`)

Sesuai SRS Bagian *Pengukuran lapangan* dan `MT-06`, definisi galat absolut untuk setiap pasangan hasil valid adalah $e_i = |w_i - r_i|$ (dalam kg), dengan $w_i$ hasil perangkat (`local_weight_kg`) dan $r_i$ hasil timbangan acuan (`reference_kg`), sehingga $\text{MAE} = \frac{1}{n}\sum_{i=1}^{n} e_i$.

| Metrik | Definisi / Rumus | Target Kelulusan | Status |
|---|---|---|---|
| **MAE** | $\frac{1}{n}\sum |w_i - r_i|$ (kg) pada $n$ pasangan valid | `≤ ______ kg` | `[ ] Menunggu Konfirmasi` |
| **Galat maksimum individu** | $\max |w_i - r_i|$ (kg) | `≤ ______ kg` | `[ ] Menunggu Konfirmasi` |
| **Tingkat keberhasilan penerimaan** | Lintasan diterima / seluruh percobaan (`%`) | `≥ ______ %` | `[ ] Menunggu Konfirmasi` |
| **Tingkat peringatan timbang ulang** | Lintasan dengan `warning_count > 0` / seluruh percobaan (`%`) | `≤ ______ %` | `[ ] Menunggu Konfirmasi` |
| **Penerimaan posisi parsial (`U-06`)** | Jumlah bobot diterima saat `fully_on_platform = false` | `______` *(diharapkan 0 kegagalan integrasi)* | `[ ] Menunggu Konfirmasi` |
| **Akurasi atribusi identitas** | Bobot resmi pada profil benar / seluruh bobot resmi | `______ %` *(target eksak SRS: 0 profil salah)* | `[ ] Menunggu Konfirmasi` |
| **Duplikasi saat replay** | Jumlah bobot resmi tambahan dari `pass_id` identik | `0` *(wajib per SRS `RK-04`)* | `[ ] Menunggu Konfirmasi` |
| **`MT-06` Laju sampel aktual & jeda** | Sampel/detik aktual (target awal 10 Hz) & jeda antarsampel (ms) | `______ Hz` / `______ ms` | `[ ] Menunggu Konfirmasi` |
| **`MT-06` Durasi ke bobot lokal stabil** | Waktu dari awal lintasan hingga bobot akhir diterima (s) | `≤ ______ s` | `[ ] Menunggu Konfirmasi` |
| **`MT-06` Waktu pemindaian RFID (`TG-01`–`TG-03`)** | Waktu dari klik *Pindai tag baru* hingga tag tampil di aplikasi (s) | `≤ ______ s` | `[ ] Menunggu Konfirmasi` |
| **`MT-06` Latensi unggah ke riwayat resmi** | Waktu dari unggahan lengkap hingga tampil di profil aplikasi (s) | `≤ ______ s` | `[ ] Menunggu Konfirmasi` |

---

## 5. Lembar Observasi Lapangan `U-06` (`sheep_recording.trial_observations`)

Kolom pada tabel berikut cocok **satu-ke-satu** dengan tabel PostgreSQL `sheep_recording.trial_observations` ([schema.sql](../system-design/sheep-recording/schema.sql#L323-L339)). Untuk percobaan lokal yang gagal sebelum diunggah (`rejected`, `timeout`, `storage_failure`), `pass_id` boleh dikosongkan (`NULL`). Data di dalam basis data dapat diekspor menjadi CSV dan tabel Markdown untuk Skripsi Bab 5 menggunakan skrip `npm run export:observations` (dari `Sheep-Recording-App`).

| `observation_id` | `farm_id` | `scale_id` | `pass_id` *(nullable)* | `observer_id` | `observed_at` *(ISO-8601 UTC)* | `local_attempt_ref` | `local_outcome` *(`accepted`\|`rejected`\|`timeout`\|`storage_failure`)* | `fully_on_platform` *(`true`\|`false`)* | `warning_count` *(`>= 0`)* | `reference_kg` *(`> 0`)* | `evidence_ref` | `notes` |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| *(auto UUID)* | | | | | | | | | | | | |
| *(auto UUID)* | | | | | | | | | | | | |
| *(auto UUID)* | | | | | | | | | | | | |
| *(auto UUID)* | | | | | | | | | | | | |
| *(auto UUID)* | | | | | | | | | | | | |

**Catatan pemrosesan analisis (`export:observations`):**
- Saat `pass_id` terisi, `trial_observations` digabungkan (`JOIN`) dengan `weighing_passes` dan `pass_decisions` untuk menghitung selisih `|local_weight_kg - reference_kg|` serta ringkasan MAE.
- Jika penyebut `n = 0`, laporkan jumlah data dan nyatakan ukuran belum dapat dihitung (sesuai SRS Bagian *Ukuran evaluasi*).
- Gunakan identitas uji pada berkas evaluasi; jangan menyertakan kredensial perangkat (`MT-02`).

---

## 6. Kandidat Judul Tugas Akhir (`[ ] Menunggu Konfirmasi`)

Menurut [project-handoff-context.md](../project-handoff-context.md#L11), judul bahasa Indonesia dan Inggris masih terbuka dan perlu mencerminkan fokus **kesinambungan identitas tag RFID** dan **rekonsiliasi unggahan tertunda** untuk **domba**.

| Pilihan | Judul Bahasa Indonesia | Judul Bahasa Inggris | Sumber / Status |
|---|---|---|---|
| **A (Judul draf proposal saat ini)** | Pengembangan Sistem Pencatatan Domba dengan Penggantian Tag RFID dan Rekonsiliasi Unggahan Tertunda dari Timbangan IoT | *Development of a Sheep Record-Keeping System with RFID Tag Replacement and Reconciliation of Delayed Uploads from an IoT Scale* | [template/proposal/main.tex](../../template/proposal/main.tex#L12-L13) — `[ ] Menunggu Konfirmasi` |
| **B (Alternatif)** | Sistem Penimbangan dan Pencatatan Domba Berbasis IoT dengan Kesinambungan Identitas RFID dan Rekonsiliasi Data Luring | *IoT-Based Sheep Weighing and Recording System with RFID Identity Continuity and Offline Data Reconciliation* | Usulan alternatif — `[ ] Menunggu Konfirmasi` |
| **C (Alternatif / revisi pembimbing)** | ________________________________________ | ________________________________________ | `[ ] Menunggu Konfirmasi` |

**Kriteria kebaruan yang disepakati bersama pembimbing (`project-handoff-context.md`):**
`________________________________________________________________________` — `[ ] Menunggu Konfirmasi`

---

## 7. Keputusan Lingkup `PR-09` (Fase 2) & Fitur Opsional

| Item | Opsi Keputusan | Status |
|---|---|---|
| **`PR-09` Penanda bobot menurut umur** | `[ ]` **Tetap Opsional/Fase 2** (skema `age_references` disiapkan & diuji lewat simulasi `U-18`, produksi menunggu acuan mitra yang ditinjau) <br/> `[ ]` **Aktifkan produksi** (lampirkan acuan kelompok yang sudah ditinjau beserta sumber & versinya) <br/> `[ ]` **Tunda sepenuhnya** di luar skripsi | `[ ] Menunggu Konfirmasi` |
| **Pratinjau bobot langsung di ponsel (opsional)** | `[ ]` Tidak disertakan di MVP · `[ ]` Sertakan (maks 1 pembaruan/detik saat daring) | `[ ] Menunggu Konfirmasi` |
| **Situs web terpisah** | `[ ]` Di luar cakupan skripsi (hanya Expo + Next.js API) · `[ ]` Sertakan (perlu spesifikasi cakupan tersendiri) | `[ ] Menunggu Konfirmasi` |
| **Ringkasan sesi penimbangan (`weighing_batches`)** | `[ ]` Tidak ditampilkan di MVP · `[ ]` Tampilkan bobot resmi & jumlah tertunda/tertahan yang diketahui aplikasi | `[ ] Menunggu Konfirmasi` |
| **Marketplace, pembeli, transaksi & konfirmasi manual sesi tertahan** | Tetap berada pada **pengembangan lanjutan** di luar skripsi (sesuai SRS Bagian 1) | `[ ] Menunggu Konfirmasi` |

---

## 8. Tanda Tangan Persetujuan Protokol

| Peran | Nama | Tanda Tangan | Tanggal |
|---|---|---|---|
| Dosen Pembimbing | ________________________ | ____________________ | ____ / ____ / 202__ |
| Pengembang Aplikasi & Backend | Muhamad Hafiz Saputra | ____________________ | ____ / ____ / 202__ |
| Pengembang Perangkat & Firmware | Lutfi | ____________________ | ____ / ____ / 202__ |
| Peternak Mitra | ________________________ | ____________________ | ____ / ____ / 202__ |
