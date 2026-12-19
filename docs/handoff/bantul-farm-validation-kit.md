# Kit Validasi Lapangan — Peternakan Mitra Bantul

- **Lokasi:** Peternakan mitra domba di Bantul (~80 ekor domba Garut)
- **Tujuan kunjungan:** Memvalidasi kondisi konektivitas kandang, kesesuaian formulir **catatan pemeliharaan**, alur membaca **riwayat pemeliharaan** dan riwayat bobot, serta keterpahaman umpan balik perangkat dan aplikasi (`MT-05`) bersama **peternak**.
- **Rujukan:** [SRS (PR-01–PR-09, TG-01–TG-06, TB-04–TB-06, MT-05)](../requirements/srs-penimbangan-domba.tex) · [project-handoff-context.md](../project-handoff-context.md)
- **Status:** Template kunjungan lapangan — seluruh kolom hasil masih kosong / **`[ ] Menunggu Konfirmasi`** untuk diisi saat kunjungan berlangsung.

> **Istilah yang digunakan:**
> - **Peternak:** pengguna timbangan dan aplikasi.
> - **Kegiatan pemeliharaan:** tindakan nyata di kandang (mis. memberi pakan, vaksinasi, pengamatan kondisi).
> - **Catatan pemeliharaan:** entri kegiatan yang disimpan pada profil domba di aplikasi.
> - **Riwayat pemeliharaan:** kumpulan catatan pemeliharaan dari waktu ke waktu pada profil domba.

---

## 1. Metadata Kunjungan & Persiapan

| Isian | Keterangan |
|---|---|
| Tanggal & waktu kunjungan | ____ / ____ / 202__ , pukul ____:____ – ____:____ WIB |
| Nama pengamat / tim | Hafiz / Lutfi / ____________________ |
| Nama peternak yang mendampingi | ____________________ |
| Jumlah populasi aktif saat kunjungan | ± ____ ekor (rumpun: ______________) |
| Versi aplikasi Expo uji | ____________________ |
| Model ponsel Android & versi OS | ____________________ |
| Endpoint server uji (lokal / AWS HTTPS) | ____________________ |
| Versi firmware / prototipe timbangan (bila dibawa) | ____________________ |

**Checklist perlengkapan sebelum berangkat:**
- [ ] Ponsel Android uji terisi penuh + aplikasi Expo terpasang
- [ ] Akun uji peternak siap digunakan (bukan akun produksi jika masih demo)
- [ ] Kartu SIM lebih dari satu operator (jika tersedia) untuk pembandingan sinyal 4G
- [ ] Aplikasi pengukur RSSI Wi-Fi / kekuatan sinyal seluler (mis. *Network Cell Info Lite* atau setara)
- [ ] Lembar cetak kit ini + alat tulis + kamera (dengan izin peternak) untuk dokumentasi titik kandang

---

## 2. Log Pengukuran Konektivitas (Per Kandang / Area Timbang)

Ukur di setiap titik tempat **peternak** akan menggunakan aplikasi atau menempatkan timbangan ESP32. Lakukan minimal **3 percobaan** `GET https://<api-host>/api/v1/health` (atau buka daftar domba) pada setiap titik.

| Titik / Kandang | Jenis Koneksi (Wi-Fi / 4G + Operator) | RSSI / Kekuatan Sinyal (`dBm` / bar) | Latensi HTTP (ms) *(Perc. 1 / 2 / 3)* | Putus-Sambung? (Ya/Tidak) | Penghalang Fisik (atap seng, dinding, jarak ke router) | Catatan / Cocok untuk Timbangan? |
|---|---|---|---|---|---|---|
| Area timbang utama | | | / / | | | `[ ] Ya` `[ ] Perlu repeater/luring` |
| Kandang 1 (__________) | | | / / | | | |
| Kandang 2 (__________) | | | / / | | | |
| Kandang 3 (__________) | | | / / | | | |
| Area gudang pakan / karantina | | | / / | | | |
| Area luar / dekat gerbang | | | / / | | | |

**Pertanyaan jaringan untuk peternak:**
- Apakah saat ini ada Wi-Fi di area kandang? `[ ] Ada` `[ ] Tidak ada` `[ ] Tidak stabil` — Jika ada, siapa penyedia & jarak dari router ke area timbang: `______________________`
- Operator seluler yang paling stabil dipakai peternak sehari-hari: `______________________`
- Pada jam berapa sinyal biasanya paling buruk atau listrik padam? `______________________`

---

## 3. Walkthrough Formulir Nyata di Kandang

Minta **peternak** memperagakan pencatatan menggunakan contoh **kegiatan pemeliharaan** nyata dari kandang hari itu. **Jangan** memberi tahu dulu harus mengisi apa—amati bagian mana yang membuat peternak ragu, menebak, atau butuh bantuan.

### 3.1 Profil Domba (`PR-01`)

| Poin yang Diuji | Sesuai? | Bagian yang Membingungkan / Istilah yang Perlu Diubah |
|---|---|---|
| Membuat profil baru **tanpa tag RFID** | `[ ] Ya` `[ ] Perlu revisi` | |
| Nama panggilan & ciri pengenal yang biasa dipakai (warna bulu, telinga, dll.) | `[ ] Ya` `[ ] Perlu revisi` | |
| Rumpun & jenis kelamin | `[ ] Ya` `[ ] Perlu revisi` | |
| Tanggal lahir & pilihan ketepatan (*tidak diketahui* / *perkiraan* / *pasti*) | `[ ] Ya` `[ ] Perlu revisi` | |
| Status domba (*aktif*, *terjual*, *mati*) tanpa menghapus riwayat | `[ ] Ya` `[ ] Perlu revisi` | |
| Pilihan induk/pejantan (`dam_id` / `sire_id`, opsional) | `[ ] Ya` `[ ] Perlu revisi` | |

### 3.2 Formulir Kesehatan — 4 Subtipe (`PR-02`, SRS `tab:formsehat`)

| Subtipe | Isian yang Diperiksa Bersama Peternak | Bisa Diisi Tanpa Menebak? | Catatan / Istilah Lokal di Kandang |
|---|---|---|---|
| **Pengamatan kondisi** | Tanggal, uraian singkat yang dilihat (tanpa diagnosis wajib), catatan tambahan | `[ ] Ya` `[ ] Tidak` | |
| **Vaksinasi** | Tanggal, nama/jenis vaksin *(wajib)*, jumlah + satuan, nomor bets, pelaksana *(opsional)* | `[ ] Ya` `[ ] Tidak` | |
| **Pemberian obat** | Tanggal, nama obat *(wajib)*, alasan, jumlah + satuan, pelaksana *(opsional)* | `[ ] Ya` `[ ] Tidak` | |
| **Pemeriksaan / perawatan lain** | Tanggal, uraian tindakan/pemeriksaan *(wajib)*, pemeriksa, hasil *(opsional)* | `[ ] Ya` `[ ] Tidak` | |

- Cek validasi pasangan jumlah + satuan: jika peternak mengisi jumlah tanpa satuan, apakah pesan perbaikan mudah dimengerti? `[ ] Ya` `[ ] Perlu revisi`
- Catatan khusus vaksin/obat yang sering diberikan di peternakan ini: `________________________________`

### 3.3 Formulir Pemberian Pakan (`PR-03`, SRS `tab:formpakan`)

| Poin yang Diuji | Sesuai? | Catatan Lapangan |
|---|---|---|
| Nama pakan yang lazim dipakai di kandang (mis. rumput gajah, konsentrat, silase) | `[ ] Ya` `[ ] Perlu revisi` | Daftar nama pakan lokal: |
| Perbedaan **pemberian individu** (jumlah + satuan diisi) vs **palung bersama** (jumlah dikosongkan) | `[ ] Ya` `[ ] Perlu revisi` | Apakah pakan biasanya ditakar per ekor? `[ ] Ya` `[ ] Tidak` `[ ] Sebagian` |
| Pilihan satuan (`kg`, `g`, `liter`, `porsi`) | `[ ] Ya` `[ ] Perlu revisi` | Satuan lain yang dipakai: |
| Kemudahan menyimpan 2 jenis pakan berbeda di hari yang sama | `[ ] Ya` `[ ] Perlu revisi` | |

### 3.4 Formulir Reproduksi — 3 Subtipe pada Profil Induk (`PR-04`, SRS `tab:formrepro`)

| Subtipe | Isian yang Diperiksa Bersama Peternak | Bisa Diisi Tanpa Menebak? | Catatan / Kebiasaan Pencatatan |
|---|---|---|---|
| **Perkawinan** | Tanggal, pilih pejantan *(opsional)*, metode perkawinan *(opsional)* | `[ ] Ya` `[ ] Tidak` | |
| **Pemeriksaan kebuntingan** | Tanggal, hasil (*bunting* / *tidak bunting* / *belum dapat dipastikan*) | `[ ] Ya` `[ ] Tidak` | |
| **Kelahiran** | Tanggal, total anak lahir (`>= 1`), lahir hidup (`0..total` atau kosong jika belum diketahui) | `[ ] Ya` `[ ] Tidak` | |

- Cek apakah peternak memahami perbedaan **lahir hidup = 0** (diketahui tidak ada yang hidup) vs **kosong** (belum diketahui): `[ ] Ya` `[ ] Perlu revisi`
- Cek apakah pesan galat saat `lahir hidup > total lahir` dipahami: `[ ] Ya` `[ ] Perlu revisi`

### 3.5 Membaca Riwayat Pemeliharaan & Riwayat Bobot (`PR-05`–`PR-08`)

- [ ] **Riwayat pemeliharaan:** Peternak dapat menemukan kembali **catatan pemeliharaan** sebelumnya berdasarkan tanggal kejadian dan memahami nama pencatat serta tombol sunting/hapus lunak untuk koreksi salah ketik.
- [ ] **Riwayat bobot (`Daftar | Grafik`):** Peternak dapat beralih antara daftar dan grafik serta memahami bahwa seluruh bobot tetap berada pada satu profil domba setelah penggantian tag RFID.
- [ ] **Tren bobot (`PR-08`):** Peternak memahami arti `% perubahan`, `PBBH (g/hari)`, pesan *Data pembanding belum cukup* (1 bobot), dan keterangan tanggal sama.
- [ ] **Pertanyaan tambahan (`PR-09`, Opsional/Fase 2):** Apakah peternak memiliki standar/acuan bobot menurut umur untuk domba Garut di kandang ini? `[ ] Ada` `[ ] Tidak ada` `[ ] Menunggu Konfirmasi` — Catatan: `______________________`

---

## 4. Prosedur Nyata Penggantian Tag RFID (`TG-06`)

Validasi alur yang benar-benar terjadi di lapangan (untuk mencocokkan SRS `TG-01`–`TG-06`):
- Seberapa sering tag hilang, rusak, atau lepas? `______________________`
- Apa yang biasanya dilakukan peternak ketika tag rusak/hilang? `______________________`
- Apakah tag fisik bekas domba terjual/mati pernah dipakai ulang ke domba lain? `[ ] Ya` `[ ] Tidak`
- Berapa lama waktu wajar bagi peternak menunggu pembacaan tag saat mengganti tag? `______________________` (pembanding rancangan awal: `ready_expires_at = 15 s`, `scan_expires_at = 45 s`)

---

## 5. Checklist Pemahaman Umpan Balik Perangkat & Aplikasi (`MT-05`)

### 5.1 Buzzer, LED, dan LCD $20\times4$ pada Timbangan (`TB-04`–`TB-06`)

| Sinyal / Tampilan | Usulan Awal | Penilaian Peternak | Preferensi Final (`[ ] Menunggu Konfirmasi`) |
|---|---|---|---|
| **Bobot akhir diterima** | Bunyi bip konfirmasi + LED hijau + bobot akhir tampil di LCD | `[ ] Jelas` `[ ] Kurang jelas` | |
| **Peringatan belum stabil (`TB-04`, tiap 10 s)** | Bunyi/kedip berbeda dari bunyi diterima | `[ ] Jelas` `[ ] Membingungkan` | |
| **Kebisingan kandang** | Apakah bunyi buzzer masih terdengar dari jarak kerja peternak? | `[ ] Terdengar` `[ ] Terlalu pelan` | |
| **Durasi tampil bobot akhir di LCD** | Sampai domba keluar / ____ detik | `[ ] Cukup` `[ ] Terlalu cepat` | Durasi: `____ s` |
| **Gagal tulis microSD (`TB-06`)** | Pesan error mencolok di LCD / LED / buzzer | `[ ] Jelas` `[ ] Perlu revisi` | |

### 5.2 Pemahaman Kalimat Status di Aplikasi Seluler (`MT-05`, `TG-01`–`TG-06`)

Minta peternak membaca tiap kalimat status **tanpa dijelaskan terlebih dahulu**, lalu tanyakan: *"Menurut Bapak/Ibu, apa yang sedang terjadi dan apa yang harus dilakukan sekarang?"*

| Status Sistem | Kalimat di Aplikasi | Jawaban Peternak (Singkat) | Dipahami Benar? | Usulan Perbaikan Kata |
|---|---|---|---|---|
| Menunggu balasan timbangan | *Memeriksa koneksi timbangan* | | `[ ] Ya` `[ ] Tidak` | |
| Siap dipindai | *Timbangan terhubung* (dekatkan tag ke pembaca) | | `[ ] Ya` `[ ] Tidak` | |
| Timbangan sibuk | *Timbangan sedang menimbang* (tunggu selesai lalu coba lagi) | | `[ ] Ya` `[ ] Tidak` | |
| Batas waktu habis | *Timbangan belum merespons* + tombol *Coba lagi* | | `[ ] Ya` `[ ] Tidak` | |
| Tag terbaca | Tampilan kode tag + tombol *Simpan* / *Batal* | | `[ ] Ya` `[ ] Tidak` | |
| Selesai / Bentrok | *Tersimpan* / pesan *Konflik* (periksa profil kembali) | | `[ ] Ya` `[ ] Tidak` | |
| Aksi pelepasan tag | *Lepas tag RFID* | | `[ ] Ya` `[ ] Tidak` | |
| Antrean tertunda (`UP-01`) | Indikator unggahan belum selesai dari timbangan | | `[ ] Ya` `[ ] Tidak` | |

---

## 6. Ringkasan Temuan & Tindak Lanjut

| # | Area (Jaringan / Formulir / Status `MT-05` / RFID) | Temuan Lapangan | Tindak Lanjut yang Diusulkan | Status |
|---|---|---|---|---|
| 1 | | | | `[ ] Menunggu Konfirmasi` |
| 2 | | | | `[ ] Menunggu Konfirmasi` |
| 3 | | | | `[ ] Menunggu Konfirmasi` |

**Konfirmasi Kunjungan:**
- Peternak Mitra: `______________________` · Tanggal: `____ / ____ / 202__`
- Pewawancara / Pengembang: `______________________` · Tanggal: `____ / ____ / 202__`
