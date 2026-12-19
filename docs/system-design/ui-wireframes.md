# Peta Layar dan *Wireframe* Antarmuka Aplikasi Peternak

- **Status:** Draf `v1.0` (18 Desember 2026)
- **Platform:** Expo / React Native (Android, *TypeScript*, `expo-router`)
- **Sumber Acuan:** [SRS Penimbangan Domba](../requirements/srs-penimbangan-domba.tex) · [Kontrak API `v1`](api-contract.md) · [Pratinjau Slide 12](../../output/Pratinjau%20slide%2012%20-%20Sketsa%20antarmuka%20peternak.png) · Referensi visual `References/Sheepin UIUX/`
- **Implementasi:** `D:\University-Hub\Sheep-Recording-App\mobile\`

Dokumen ini memetakan struktur navigasi, tata letak setiap layar, salinan teks berbahasa Indonesia yang terikat pada ID kebutuhan SRS (`PR-01`–`PR-09`, `AP-01`–`AP-02`, `TG-01`–`TG-06`, `MT-04`–`MT-05`, `UP-01`), serta matriks keadaan tepi (*edge cases*) bagi **peternak** dan penguji.

---

## 1. Pedoman Istilah dan Gaya Visual

### 1.1 Konsistensi Istilah Proyek
| Istilah Wajib | Penggunaan pada Antarmuka |
|---|---|
| **peternak** | Sebutan untuk pengguna aplikasi dan timbangan (bukan *user* atau *operator umum*). |
| **catatan pemeliharaan** | Satu entri kesehatan, pemberian pakan, atau reproduksi yang disimpan pada profil domba. |
| **riwayat pemeliharaan** | Kumpulan catatan pemeliharaan aktif dari waktu ke waktu pada profil domba. |
| **kegiatan pemeliharaan** | Tindakan nyata peternak di kandang (misalnya memberi pakan, vaksinasi, atau pemeriksaan). |
| **bobot resmi** | Hasil timbang yang lolos validasi dan rekonsiliasi interval tag oleh server (berbeda dari bobot lokal di LCD/antrean). |

### 1.2 Palet Warna Kontras Tinggi (Ramah Kandang)
Mengadaptasi estetika hijau hutan dari referensi *Sheepin UIUX* dengan kontras tinggi agar mudah dibaca di bawah cahaya kandang maupun luar ruang:

| Token | Nilai Heksadesimal | Kegunaan |
|---|---|---|
| `primary` | `#124532` | Header utama, kartu ringkasan peternakan, tombol aksi utama, FAB `+` |
| `secondary` | `#1D6348` | Status aktif, aksen grafik bobot, tautan interaktif |
| `mint` | `#E6F2EC` | Latar *badge* tag aktif, filter terpilih, avatar inisial, sorotan lembut |
| `surface` | `#F7F9F8` | Latar layar utama (*canvas*) |
| `card` | `#FFFFFF` | Latar kartu, formulir, dan lembar detail (*modal*) |
| `border` | `#DCE5E0` | Garis tepi kartu, pemisah daftar, input formulir |
| `text` | `#10231B` | Teks utama (kontras tinggi) |
| `muted` | `#52665D` | Label sekunder, tanggal, keterangan bantu |
| `alert` | `#B42318` (latar `#FEF3F2`) | Kesalahan validasi, gagal jaringan, tombol *Lepas tag*, konflik |
| `warning` | `#B54708` (latar `#FFFAEB`) | Antrean timbangan tertunda, timbangan sibuk/kedaluwarsa, label `PR-09` |

---

## 2. Pohon Navigasi Aplikasi

```mermaid
flowchart TD
    Root["Root Layout<br/>(QueryClient + AuthProvider)"]
    Login["/(auth)/login<br/>Masuk & Pengaturan URL API"]

    subgraph Tabs["/(tabs) — Navigasi Bawah 2 Tab"]
        List["/(tabs)/index<br/>Daftar Domba"]
        Account["/(tabs)/account<br/>Akun & Timbangan"]
    end

    SheepNew["/sheep/new<br/>Tambah Profil Domba"]
    SheepDetail["/sheep/[sheepId]<br/>Profil Domba (Hub)"]
    SheepEdit["/sheep/[sheepId]/edit<br/>Ubah Profil & Status"]
    RecordNew["/sheep/[sheepId]/records/new<br/>Tambah Catatan Pemeliharaan"]
    RecordEdit["/sheep/[sheepId]/records/[category]/[entryId]<br/>Sunting Catatan Pemeliharaan"]
    Rfid["/sheep/[sheepId]/rfid<br/>Kelola Tag RFID"]
    Audit["/audit<br/>Audit Sesi (Tester / Admin)"]

    Root -->|"Belum masuk / 401"| Login
    Login -->|"Autentikasi berhasil"| List
    Root -->|"Sesi aktif"| List

    List <--> Account
    List -->|"FAB + Tambah Domba"| SheepNew
    SheepNew -->|"Berhasil disimpan"| SheepDetail
    List -->|"Ketuk domba"| SheepDetail

    SheepDetail -->|"Ubah profil"| SheepEdit
    SheepDetail -->|"Tambah catatan"| RecordNew
    SheepDetail -->|"Detail modal -> Sunting"| RecordEdit
    SheepDetail -->|"Kelola Tag RFID"| Rfid

    Account -->|"Hanya peran tester / admin"| Audit
    Account -->|"Keluar (hapus cache & token)"| Login
```

---

## 3. *Wireframe* per Layar dan Pemetaan SRS

### 3.1 Masuk & Pemilihan Server API (`/(auth)/login`)
**SRS:** `AP-01`, `MT-01`, `U-12`, `U-15`

```text
+------------------------------------------+
|  [Ikon Domba]                            |
|  Pencatatan Domba                        |
|  Masuk untuk mengelola profil, riwayat   |
|  pemeliharaan, dan tag RFID.             |
|                                          |
|  +------------------------------------+  |
|  | Server API                         |  |
|  | [ http://192.168.1.10:3000/api/v1 ]|  |
|  | (Simpan URL)  [Lokal LAN] [HTTPS]  |  |
|  +------------------------------------+  |
|                                          |
|  Mode Autentikasi: (o) Dev Lokal (•) SB  |
|                                          |
|  Email                                   |
|  [ farmer1@test.local                 ]  |
|  Kata Sandi                              |
|  [ ••••••••••••                       ]  |
|                                          |
|  [              Masuk                 ]  |
|                                          |
|  --- Akses Cepat Pengujian (local_jwt)---|
|  [Budi Peternak • Farm Bantul]           |
|  [Hafiz Penguji • Tester]                |
|  [Sari Farm Lain • Uji Akses U-12]       |
+------------------------------------------+
```

**Catatan perilaku:**
- URL dasar API dapat diubah langsung di layar ini dan disimpan pada `expo-secure-store`, memudahkan pergantian antara IP LAN lokal dan domain HTTPS AWS pada ponsel Android fisik.
- Saat **Keluar**, terjadi respons `401 Unauthorized`, atau pergantian akun (`AP-01`, `U-15`), aplikasi segera memanggil `queryClient.clear()` dan menghapus token di `SecureStore`.

---

### 3.2 Daftar Domba (`/(tabs)/index`)
**SRS:** `PR-01`, `UP-01`, `MT-01` — selaras dengan Slide 12 dan *Sheepin UIUX* (`Home Page.jpg` & `Live Stock Page.jpg`).

```text
+------------------------------------------+
|  Halo, Budi Peternak              [B]    |
|  +------------------------------------+  |
|  | PETERNAKAN              [• AKTIF]  |  |
|  | Farm Bantul                        |  |
|  | DOMBA TERDAFTAR   TIMBANGAN        |  |
|  | 2                 1 terhubung      |  |
|  +------------------------------------+  |
|  [!] 2 sesi di antrean timbangan belum   |  <-- tampil hanya bila
|      diunggah (Timbangan Kandang Utama)  |      reported_queue_count > 0
|                                          |
|  [ Q  Cari nama, ciri, atau tag aktif ]  |
|  (Aktif) (Terjual) (Mati) (Semua)        |
|                                          |
|  +------------------------------------+  |
|  | Domba D1                  31,4 kg >|  |
|  | Bercak hitam telinga kiri          |  |
|  | [Tag 900118000000001]  15 Nov 2026 |  |
|  +------------------------------------+  |
|  +------------------------------------+  |
|  | Domba D2                    —   >  |  |
|  | Tanduk melingkar putih             |  |
|  | [Belum ada tag]                    |  |
|  +------------------------------------+  |
|                                     (+)  |  <-- FAB + Tambah Domba
+------------------------------------------+
|   [Domba - Aktif]     [Akun & Timbangan] |
+------------------------------------------+
```

**Keadaan khusus:**
- **Daftar kosong (0 domba):** Ikon domba melingkar, judul *"Belum ada profil domba"*, penjelasan *"Tambahkan profil domba pertama untuk mulai mencatat kegiatan pemeliharaan dan hasil timbang."*, dan tombol **Tambah domba** (berbeda tegas dari kegagalan jaringan).
- **Filter/pencarian tanpa hasil:** *"Tidak ada domba yang cocok dengan pencarian."* dan tombol **Hapus filter**.
- **Gagal memuat:** Kotak peringatan merah muda dengan alasan kesalahan dan tombol **Coba lagi**.

---

### 3.3 Akun & Timbangan (`/(tabs)/account`)
**SRS:** `AP-01`, `UP-01`, `MT-04`, `U-15`

```text
+------------------------------------------+
|  Akun & Timbangan                        |
|                                          |
|  +------------------------------------+  |
|  | [B]  Budi Peternak                 |  |
|  |      Peran: Peternak               |  |
|  |      Peternakan: Farm Bantul       |  |
|  |      Zona waktu: Asia/Jakarta      |  |
|  +------------------------------------+  |
|                                          |
|  Status Timbangan                        |
|  +------------------------------------+  |
|  | Timbangan Kandang Utama   [Siaga]  |  |
|  | Kode: SCALE-TEST-01                |  |
|  | Terakhir terhubung: 18 Des, 14:40  |  |
|  | Antrean dilaporkan: 0 sesi         |  |
|  | Firmware: 0.1.0-sim                |  |
|  +------------------------------------+  |
|                                          |
|  +------------------------------------+  |  <-- hanya role tester / admin
|  | Audit Sesi Penimbangan (Penguji) > |  |
|  +------------------------------------+  |
|                                          |
|  Server API aktif                        |
|  http://192.168.1.10:3000/api/v1         |
|                                          |
|  [              Keluar                ]  |
+------------------------------------------+
|      [Domba]       [Akun & Timbangan*]   |
+------------------------------------------+
```

---

### 3.4 Tambah / Ubah Profil Domba (`/sheep/new` & `/sheep/[sheepId]/edit`)
**SRS:** `PR-01`, `PR-04`, `PR-09`, `U-01`

```text
+------------------------------------------+
|  <-  Tambah Profil Domba                 |
|  (Tag RFID belum wajib saat membuat      |
|   profil baru.)                          |
|                                          |
|  Nama / Nomor Domba *                    |
|  [ Domba D1                           ]  |
|  Ciri Pengenal                           |
|  [ Bercak hitam telinga kiri          ]  |
|  Rumpun                                  |
|  [ Garut                              ]  |
|  Jenis Kelamin                           |
|  (•) Betina   ( ) Jantan   ( ) Belum tahu|
|  Kepastian Tanggal Lahir                 |
|  ( ) Belum diketahui ( ) Perkiraan (•) Pasti
|  Tanggal Lahir (YYYY-MM-DD)              |
|  [ 2026-01-15                         ]  |
|  Status Domba (hanya saat Ubah)          |
|  (•) Aktif   ( ) Terjual   ( ) Mati      |
|  Induk Betina (opsional)                 |
|  [ Pilih profil domba induk         v ]  |
|  Pejantan (opsional)                     |
|  [ Pilih profil domba pejantan      v ]  |
|                                          |
|  [           Simpan Profil            ]  |
+------------------------------------------+
```

**Aturan validasi:**
- Nama domba wajib diisi; **tag RFID tidak wajib** pada saat pembuatan (`PR-01`).
- `birth_date` dan `birth_precision` selalu berpasangan: memilih `unknown` mengosongkan `birth_date`, sedangkan `estimated` atau `exact` mewajibkan `YYYY-MM-DD` valid.
- `dam_id` dan `sire_id` tidak boleh merujuk pada domba yang sama maupun pada dirinya sendiri.
- Mengubah nama, ciri pengenal, status (`active`/`sold`/`deceased`), atau tag mempertahankan `sheep_id` tetap beserta seluruh riwayat.

---

### 3.5 Profil Domba — Hub Utama (`/sheep/[sheepId]`)
**SRS:** `PR-01`, `PR-05`–`PR-09`, `UP-01`, `U-14`, `U-16`, `U-17`, `U-18` — mengacu langsung pada Slide 12.

```text
+------------------------------------------+
|  <-  Domba D1                   [Ubah]   |
|      Profil domba • Garut • Betina       |
|      Bercak hitam telinga kiri           |
|      [Status: Aktif]  [Tag aktif: A]     |
|                                          |
|  [!] 1 sesi tertunda di antrean timbangan|  <-- UP-01 (jika > 0)
|                                          |
|  +------------------------------------+  |
|  | [!] Bobot di bawah acuan umur      |  |  <-- PR-09 (hanya bila aktif &
|  |     Ketuk untuk melihat rincian    |  |      below_reference)
|  +------------------------------------+  |
|                                          |
|  RIWAYAT BOBOT         [ Daftar | Grafik]|
|  +------------------------------------+  |
|  | Perubahan       PBBH               |  |
|  | +4,7%           +100 g/hari        |  |
|  | 1 Nov 2026 (30,0 kg) ->            |  |
|  | 15 Nov 2026 (31,4 kg)              |  |
|  +------------------------------------+  |
|  (Daftar)                                |
|   15 Nov 2026, 09:05   31,4 kg           |
|   • Tag aktif saat keputusan: Tidak*     |  <-- U-07/U-14 audit hint halus
|   1 Nov 2026, 09:10    30,0 kg           |
|  (atau Grafik SVG kontinu lintas tag)    |
|   32 |                ●                  |
|   30 |  ●                                |
|      +-------------------                |
|        1 Nov        15 Nov               |
|                                          |
|  RIWAYAT PEMELIHARAAN   [+ Tambah]       |
|  Filter: (Semua) (Kesehatan) (Pakan) (Rp)|
|  +------------------------------------+  |
|  | 12 Nov • Reproduksi                |  |
|  | Lahir 2 anak (2 lahir hidup)     > |  |
|  +------------------------------------+  |
|  +------------------------------------+  |
|  | 5 Nov • Pemberian pakan            |  |
|  | Konsentrat, 250 g diberikan      > |  |
|  +------------------------------------+  |
|  +------------------------------------+  |
|  | 3 Nov • Kesehatan                  |  |
|  | Pengamatan kondisi: Kaki kiri... > |  |
|  +------------------------------------+  |
+------------------------------------------+
|  Tag aktif: A        [ Kelola Tag RFID ] |  <-- Bilah bawah tetap (Slide 12)
+------------------------------------------+
```

**Detail modal catatan pemeliharaan (ketuk salah satu baris):**
- Menampilkan kategori, tanggal kejadian, rincian lengkap sesuai jenis, **nama pencatat** (`recorded_by_name`), waktu pencatatan, dan jejak suntingan terakhir jika ada.
- Menyediakan tombol **Sunting catatan** dan **Hapus catatan** (penghapusan lunak dengan konfirmasi; data tetap tersimpan untuk jejak audit `MT-04`).
- Menampilkan alasan *"Belum dapat dinilai"* ketika `PR-09` diaktifkan namun tanggal lahir masih `unknown`/`estimated` atau tidak ada acuan yang cocok (`U-18`).

---

### 3.6 Formulir Tambah / Sunting Catatan Pemeliharaan
(`/sheep/[sheepId]/records/new` & `/sheep/[sheepId]/records/[category]/[entryId]`)
**SRS:** `PR-02`–`PR-05`, `AP-02`, `U-01`, `U-15`

```text
+------------------------------------------+
|  <-  Tambah Catatan Pemeliharaan         |
|      Profil: Domba D1                    |
|                                          |
|  Kategori                                |
|  (• Kesehatan) (Pakan) (Reproduksi)      |
|                                          |
|  Tanggal Kejadian * (YYYY-MM-DD)         |
|  [ 2026-11-05                         ]  |
|                                          |
|  --- Bila KESEHATAN (PR-02) ---          |
|  Jenis: [Pengamatan] [Vaksinasi]         |
|         [Obat]       [Perawatan lain]    |
|  Uraian / Nama Produk *                  |
|  Jumlah (opsional, vaksin/obat) + Satuan |
|  No. Bets / Pelaksana / Alasan / Catatan |
|                                          |
|  --- Bila PEMBERIAN PAKAN (PR-03) ---    |
|  Jenis Pakan * [ Konsentrat           ]  |
|  Jumlah (opsional) [ 250 ]  Satuan [g v] |
|  (Kosongkan keduanya bila palung bersama)|
|  Catatan [ pemberian sore             ]  |
|                                          |
|  --- Bila REPRODUKSI (PR-04) ---         |
|  Peristiwa: [Perkawinan] [Cek Bunting]   |
|             [Kelahiran]                  |
|  • Perkawinan: Pejantan (≠ induk), metode|
|  • Cek Bunting: Bunting / Tidak / Belum  |
|  • Kelahiran: Total lahir (≥1),          |
|               Lahir hidup (0..total)     |
|                                          |
|  [!] Pesan kesalahan jika gagal (isian   |
|      tetap dipertahankan di formulir)    |
|                                          |
|  [           Simpan Catatan           ]  |
+------------------------------------------+
```

**Keamanan penyimpanan ulang (`AP-02`, `U-15`):**
- Saat layar **Tambah** dibuka, aplikasi membuat satu UUID v4 `entry_id` menggunakan `expo-crypto`.
- Jika permintaan jaringan gagal atau respons hilang, seluruh isian **dipertahankan** dan percobaan ulang berikutnya **menggunakan kembali `entry_id` yang sama** agar tidak menghasilkan duplikasi.
- Setelah server mengonfirmasi penyimpanan (`200`/`201`), layar baru menampilkan konfirmasi berhasil dan menutup formulir. Membuka formulir untuk **kegiatan pemeliharaan** baru akan menghasilkan `entry_id` baru (sehingga dua kegiatan identik pada hari yang sama tetap tersimpan sebagai dua baris berbeda).

---

### 3.7 Kelola Tag RFID (`/sheep/[sheepId]/rfid`)
**SRS:** `TG-01`–`TG-06`, `MT-05`, `U-02`–`U-04`, `U-07` — mengacu langsung pada Slide 12.

```text
+------------------------------------------+
|  <-  Domba D1                            |
|      Kelola Tag RFID                     |
|                                          |
|  +------------------------------------+  |
|  | Tag aktif saat ini                 |  |
|  | 900118000000001     [  Lepas tag ] |  |  <-- merah garis tepi (TG-06)
|  +------------------------------------+  |
|                                          |
|  Pilih Timbangan                         |
|  (•) Timbangan Kandang Utama (SCALE-...) |
|                                          |
|  Status Pemindaian (MT-05)               |
|  +------------------------------------+  |
|  | • Timbangan terhubung — tempelkan  |  |
|  |   tag baru pada pembaca RFID       |  |
|  |   Sisa waktu: 42 dtk               |  |
|  +------------------------------------+  |
|                                          |
|  [        Pindai tag baru             ]  |  <-- atau "Pasang tag pertama"
|                                              bila belum ada tag aktif
|  +------------------------------------+  |
|  | Tag terbaca                        |  |
|  | 900118000000002                    |  |
|  | Periksa kode sebelum menyimpan     |  |
|  | [     Simpan     ] [    Batal    ] |  |
|  +------------------------------------+  |
|                                          |
|  Riwayat Penugasan Tag                   |
|  • 900118000000001 (Aktif)               |
|    Mulai: 1 Nov 2026, 08:00 • Budi       |
+------------------------------------------+
```

**Catatan perilaku:**
- Aplikasi melakukan *polling* `GET /api/v1/scan-requests/:requestId` setiap **1 detik** selama status berada pada `waiting` atau `ready`.
- Jika peternak menekan **Batal**, aplikasi memanggil `POST /api/v1/scan-requests/:requestId/cancel` dan menghentikan *polling* tanpa mengubah penugasan.
- Tombol **Lepas tag** meminta konfirmasi lalu memanggil `POST /api/v1/sheep/:sheepId/tags/remove` dengan `expected_assignment_id` saat ini.

---

### 3.8 Audit Sesi Penimbangan (`/audit` — Khusus `tester` / `admin`)
**SRS:** `MT-04`, `RK-03`, `U-08`–`U-14`

```text
+------------------------------------------+
|  <-  Audit Sesi Penimbangan              |
|      Khusus peran Penguji / Admin        |
|                                          |
|  [ Q  Cari pass_id / tag asli         ]  |
|  (Semua) (Resmi) (Tanpa Tag) (Jam Ragu)  |
|                                          |
|  +------------------------------------+  |
|  | 31,4 kg           [resmi / official]|  |
|  | Pass: 01941234-...                 |  |
|  | Tag asli: 900118000000001          |  |
|  | Skala: SCALE-TEST-01 (45 sampel)   |  |
|  | Ukur   : 18 Des 2026, 07:35        |  |
|  | Terima : 18 Des 2026, 09:12        |  |
|  | Penugasan aktif saat keputusan: Ya |  |
|  +------------------------------------+  |
+------------------------------------------+
```

---

## 4. Matriks Keadaan Tepi (*Edge Cases*)

### 4.1 Keadaan Umum Daftar, Profil, dan Riwayat Bobot
| Konteks | Kondisi | Tampilan Bahasa Indonesia | Aksi / Perilaku |
|---|---|---|---|
| Daftar Domba | Memuat data | Indikator muat (`ActivityIndicator`) + *"Memuat daftar domba..."* | Tombol dinonaktifkan sementara |
| Daftar Domba | Kosong (belum ada profil) | *"Belum ada profil domba"* | Tombol **Tambah domba** |
| Daftar Domba | Gagal jaringan / 5xx | *"Gagal memuat data"* + detail error | Tombol **Coba lagi** (berbeda dari kosong) |
| Daftar / Profil | `reported_queue_count > 0` (`UP-01`) | *"`N` sesi di antrean timbangan belum diunggah"* | Banner kuning peringatan pada header |
| Riwayat Bobot | 0 bobot resmi (`PR-07`) | *"Belum ada bobot resmi"* (pada mode Daftar & Grafik) | Tidak menampilkan grafik kosong menyesatkan |
| Riwayat Bobot | 1 bobot resmi (`PR-08`) | *"Data pembanding belum cukup"* + bobot tunggal | Tidak menghitung persentase/PBBH |
| Riwayat Bobot | 2 bobot, tanggal sama `d = 0` (`PR-08`, `U-17`) | Persentase perubahan tampil (mis. `+1,3%`), PBBH `-`, keterangan *"PBBH memerlukan dua tanggal ukur berbeda."* | Kedua tanggal ukur tetap ditampilkan |
| Riwayat Bobot | `w_1 <= 0` (`PR-08`) | *"Persentase tidak dapat dihitung"* | Menghindari pembagian nol |
| Riwayat Bobot | ≥ 2 bobot beda tanggal (`PR-08`) | `Perubahan +4,7%`, `PBBH +100 g/hari`, tanggal awal & akhir (format koma desimal Indonesia) | Urutan berdasarkan `measured_at` |
| Profil (`PR-09`) | Opsional aktif & di bawah batas | Label *"Bobot di bawah acuan umur"* | Ketuk membuka rincian umur, batas kg, sumber |
| Profil (`PR-09`) | Tanggal lahir `unknown`/`estimated` atau tanpa acuan | *"Belum dapat dinilai"* + alasan spesifik | Tidak memunculkan label peringatan palsu |
| Riwayat Pemeliharaan | 0 catatan (`PR-05`) | *"Belum ada catatan pemeliharaan"* | Tombol **Tambah catatan** |
| Formulir Catatan | Gagal simpan / timeout (`AP-02`) | Banner merah kesalahan; **isian tetap utuh** | **Simpan ulang** memakai UUID `entry_id` sama |
| Sesi / Autentikasi | `401` / Keluar / Ganti akun (`AP-01`, `U-15`) | Dialihkan ke `/(auth)/login` | `queryClient.clear()` + hapus token `SecureStore` |

### 4.2 Enam Keadaan Pemindaian RFID (`MT-05`, `TG-01`–`TG-05`)
| # | Status Server (`scan_requests.state`) | Teks Status pada Layar | Warna | Tombol Aktif |
|---|---|---|---|---|
| 1 | `waiting` | **Memeriksa koneksi timbangan** | Biru/Abu lembut | **Batal** |
| 2 | `ready` | **Timbangan terhubung — tempelkan tag baru pada pembaca RFID** | Hijau lembut (`#E6F2EC`) | **Batal** (+ hitung mundur `scan_expires_at`) |
| 3 | `busy` | **Timbangan sedang dipakai menimbang** — *"Tunggu penimbangan selesai, lalu coba lagi."* | Kuning (`#FFFAEB`) | **Coba lagi** |
| 4 | `expired` / timeout lokal | **Timbangan belum merespons** | Kuning/Merah | **Coba lagi** |
| 5 | `scanned` | **Tag terbaca** — menampilkan `scanned_tag` untuk diperiksa peternak | Hijau (`#E6F2EC`) | **Simpan** & **Batal** |
| 6a | `saved` | **Tersimpan** — penugasan aktif diperbarui pada profil | Hijau solid (`#124532`) | Kembali ke profil / pindai lagi |
| 6b | HTTP `409` saat *Simpan* | **Konflik** — *"Penugasan tag telah berubah atau tag sudah dipakai domba lain. Muat ulang profil dan coba lagi."* | Merah (`#FEF3F2`) | **Muat ulang profil** / **Coba lagi** |

---

## 5. Pemetaan Kebutuhan SRS ke Layar

| ID SRS | Ringkasan | Layar / Komponen |
|---|---|---|
| `PR-01` | Akses, buat, cari, ubah profil & status tanpa tag wajib | `/(tabs)/index`, `/sheep/new`, `/sheep/[sheepId]/edit` |
| `PR-02` | Catatan kesehatan (4 subtipe + dosis/satuan) | `/sheep/[sheepId]/records/new`, `[category]/[entryId]` |
| `PR-03` | Catatan pemberian pakan (jumlah+satuan opsional berpasangan) | `/sheep/[sheepId]/records/new`, `[category]/[entryId]` |
| `PR-04` | Catatan reproduksi (3 subtipe, `born_alive <= total_born`) | `/sheep/[sheepId]/records/new`, `[category]/[entryId]` |
| `PR-05` | Riwayat pemeliharaan terurut + sunting & hapus lunak | `/sheep/[sheepId]` (daftar & modal detail) |
| `PR-06` | Riwayat bobot resmi berurut waktu ukur | `/sheep/[sheepId]` (mode `Daftar`) |
| `PR-07` | Grafik bobot individual lintas penggantian tag | `/sheep/[sheepId]` (mode `Grafik`, `react-native-svg`) |
| `PR-08` | Perubahan % dan PBBH g/hari (termasuk 1-bobot & `d = 0`) | `/sheep/[sheepId]` (kartu tren) |
| `PR-09` | Label bobot di bawah acuan umur (opsional / Fase 2) | `/sheep/[sheepId]` (badge & modal alasan) |
| `AP-01` | Sesi berakhir, keluar, dan pembersihan cache saat ganti akun | `src/lib/auth.tsx`, `src/lib/api.ts`, `/(auth)/login` |
| `AP-02` | Kepastian simpan & UUID `entry_id` stabil saat ulang | `/sheep/[sheepId]/records/new` |
| `TG-01`–`TG-06` | Permintaan pindai, kesiapan, batal/kedaluwarsa, pasang, ganti, lepas | `/sheep/[sheepId]/rfid` |
| `MT-04` | Keterlacakan sesi uji & pencatat | `/audit`, modal detail catatan pemeliharaan |
| `MT-05` | Enam umpan balik pemindaian RFID yang jelas | `/sheep/[sheepId]/rfid` |
| `UP-01` | Indikator antrean timbangan tertunda | `/(tabs)/index`, `/(tabs)/account`, `/sheep/[sheepId]` |
