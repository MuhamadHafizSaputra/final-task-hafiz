# Remediasi Bab 1 proposal

**Prompt Goal Mode** — Selesaikan daftar di bawah pada Bab 1 proposal, verifikasi PDF, dan ulangi pembacaan sebagai dosen ilmu komputer yang baru mengenal proyek sampai satu putaran penuh tidak menemukan masalah baru dalam lingkup. Catat temuan, bukti, dan status di berkas ini.

Edit naskah hanya di `template/proposal/chapters/bab1-pendahuluan.tex`. Gunakan Bab 2, Bab 3, SRS, dan pedoman 4.3.1 untuk pemeriksaan silang. Gunakan naskah bersih tanpa sorotan untuk remediasi ini. Catat perubahan di luar Bab 1 sebagai tindak lanjut.

## Daftar revisi

| ID | Tindakan | Definisi selesai | Subagen khusus |
|---|---|---|---|
| [x] R01 | Dokumentasikan kondisi mitra dan perkuat dasar pencatatan individu. | Lokasi, ras, jumlah domba, praktik pencatatan, dan cara memperoleh informasi didukung catatan jika tersedia. Pembuka memakai rujukan pencatatan yang langsung relevan, misalnya Dtreo atau ICAR. Data yang belum diketahui dicatat untuk konfirmasi. | Ya, verifikasi bukti lapangan dan pustaka. |
| [x] R02 | Ringkas latar belakang dan rapikan transisi dari kebutuhan peternak menuju kontribusi capstone. Hapus paragraf preferensi pembeli Garut dan janji observasi yang belum didukung metode. Padatkan literatur dan PBBH. | Tiap paragraf mengantar gagasan berikutnya. Detail studi dan evaluasi dirujuk ke bab terkait. PBBH tetap diperkenalkan, dengan bobot resmi didefinisikan sebelum dipakai. | Tidak. |
| [x] R03 | Jelaskan urgensi pergantian tag sesuai temuan Karakus dkk. | Angka 4 dari 380 tag elektronik dalam tujuh bulan diverifikasi pada sumber asli dan dijelaskan dalam konteks studi. Argumen bertumpu pada dampak putusnya riwayat individu, tanpa menganggap angka itu berlaku pada mitra. | Ya, gabungkan dengan R01. |
| [x] R04 | Ringkas skenario A/B dan jelaskan mekanisme antrean serta alasan menahan hasil lama. | Pembaca memahami waktu ukur, waktu perubahan penugasan, dan waktu keputusan. Koneksi pulih sebelum unggahan lama selesai dalam skenario uji. Jelaskan kebijakan prototipe, penyimpanan bukti, dan kiriman ulang identik sesuai RK-01–RK-04 dan U-14. | Ya, verifikasi SRS. |
| [x] R05 | Tambahkan subsubbab singkat Definisi Istilah. | ESP32 dan tag telinga RFID diperkenalkan sebelum 1.2. Bobot stabil pada perangkat dan bobot resmi pada profil jelas. Gunakan sesi penimbangan, unggahan, pengiriman ulang, serta layanan penerimaan dan rekonsiliasi secara konsisten. Peran penulis dan rekan dapat dipetakan ke Bab 3. | Tidak, pemeriksa SRS meninjau hasil. |
| [x] R06 | Perjelas rumusan 1–2, pertahankan kesinambungan identitas di rumusan 3, dan pecah rumusan 4 menjadi unggahan setelah retag serta pencegahan duplikasi. | Lima pertanyaan substantif memiliki hasil yang dapat dinilai. Pengujian menjadi cara menjawabnya. MAE terhadap timbangan acuan menjelaskan evaluasi perangkat dalam integrasi bersama. | Tidak. |
| [x] R07 | Ringkas batasan dan perjelas peran Lutfi/Hafiz. | Cek ras, jumlah domba/peternakan/timbangan, OS, konektivitas dan sumber waktu. Nyatakan batas yang terverifikasi, catat keputusan terbuka sebelum uji dan rujuk prosedur rinci ke Bab 3. Pisahkan penilaian perangkat dari evaluasi aplikasi dan layanan. | Ya, gabungkan dengan R04. |
| [x] R08 | Nomori tujuan sesuai rumusan dan konkretkan manfaat praktis serta akademik. Jelaskan kedudukan SRS. | Satu tujuan per rumusan. Manfaat menyebut penggunaan konkret. SRS tersedia sebagai dokumen pendamping dan sumber skenario uji. Status persetujuan kriteria oleh mitra/pembimbing dijelaskan sesuai bukti. | Tidak. |
| [x] R09 | Kaitkan roadmap dengan data sensor dalam kerja peternak. Seragamkan sitasi dan rapikan kalimat, ejaan, serta sorotan. | Status draf dan halaman roadmap akurat. PDF Bab 1 bersih dari sorotan. Temuan di luar lingkup dicatat. | Tidak. |

## Siklus verifikasi

1. Centang setiap revisi setelah definisi selesai terpenuhi. Simpan lokasi naskah dan bukti sumber di bawah. Jika memakai pustaka baru, ikuti AGENTS.md, periksa teks lengkap, tambahkan BibTeX, dan simpan PDF dalam `References/Journal/`.
2. Kompilasi proposal dengan resep di main.tex. Periksa halaman Bab 1 secara visual dan cek sitasi, rujukan silang, urutan rumusan dan tujuan, serta konsistensi dengan SRS dan Bab 3.
3. Gunakan satu subagen penguji baca-saja tanpa ringkasan proyek untuk pembacaan pertama. Minta pemeriksaan istilah saat pertama muncul, hubungan antarparagraf, ketepatan klaim, ejaan, dan alur kelima subbab. Setelah itu cocokkan dengan sumber. Jika subagen tidak tersedia, lakukan pembacaan terpisah dan catat keterbatasannya.
4. Untuk setiap temuan baru, catat ID, putaran, lokasi, masalah, tindakan, definisi selesai, perlu/tidaknya subagen khusus, bukti, dan status. Perbaiki, kompilasi, dan baca ulang seluruh bab sampai satu putaran penuh bersih.
5. Uji apakah pembaca dapat menjawab lima pertanyaan sidang tentang bukti di luar mitra, penahanan bobot tag lama, relevansi kehilangan tag, dasar kriteria SRS, dan atribusi hasil akurasi. Catat keterbatasan bukti yang masih memerlukan konfirmasi.

## Log pemeriksaan dan tindak lanjut

- R01–R03. Pembuka dan alasan pencatatan diperiksa terhadap Savoia hlm. 220–221. Karakus Tabel 2 hlm. 289 mengonfirmasi 4/380 hingga tujuh bulan. Klaim mitra dibatasi pada diskusi awal. Preferensi Garut dan janji observasi dihapus.
- R04–R05. SRS TB-05/06, UP-01–04, RK-01–04, dan U-14 mendukung definisi, antrean, dan keputusan pencatatan.
- R06–R08. Lima rumusan dipasangkan dengan lima tujuan. Galat perangkat dan evaluasi perangkat lunak dibedakan. SRS tersedia di `docs/requirements/srs-penimbangan-domba.pdf`. Kriteria lapangan masih akan disepakati. Konfirmasi: lokasi dan jumlah peternakan, ras dan jumlah domba, praktik pencatatan, metadata diskusi, OS sasaran, jumlah perangkat lapangan dan parameter waktu. Skenario satu perangkat pada SRS tidak menetapkan jumlah perangkat lapangan.
- R09. Draf roadmap DIKE hlm. 22, Tabel 4.1, diperiksa. PDF halaman 7–12 diperiksa secara visual setelah XeLaTeX–BibTeX dan dua XeLaTeX lanjutan. Tidak ada sorotan revisi atau rujukan tak terselesaikan di Bab 1.
- Tindak lanjut Bab 3: baris 63 menyebut empat rumusan. Kelompok kebutuhan rekonsiliasi sebelumnya kini mencakup dua rumusan, unggahan tertunda dan kiriman ulang.

| ID dan putaran | Lokasi dan temuan | Perbaikan dan definisi selesai | Subagen khusus | Status |
|---|---|---|---|---|
| T01 / 1 | 1.1, bukti mitra dan antrean belum jelas | Bedakan diskusi awal dari skenario uji dan pisahkan permintaan pindai dari proses unggah. Pembaca dapat menjelaskan urutan yang dikendalikan penguji. | Ya, penguji independen. | Selesai |
| T02 / 1 | 1.2–1.4, bukti dan status kiriman belum terukur | Sebutkan penguji, ID sesi, basis data, tag, waktu ukur, hasil lokal, alasan, dan perbedaan kiriman identik dan konflik. | Ya, penguji independen. | Selesai |
| T03 / 1–2 | 1.1 dan 1.3, kebijakan dan PBBH | Jelaskan batas konfirmasi manual, hasil sesi 09.50, konsekuensi pengurangan riwayat resmi, dan dasar dua bobot terbaru. | Ya, penguji independen. | Selesai |
| T04 / 3 | Pengantar 1.2, dua jenis identitas tercampur | Riwayat tag menilai unggahan tertunda dan ID sesi mengenali kiriman terdahulu. | Ya, penguji independen. | Selesai |
| Audit / 4 | Seluruh Bab 1 | Pembacaan penuh setelah T04 menghasilkan nol temuan baru dalam lingkup. | Ya, penguji independen. | Lulus |
- Di luar lingkup: “dapat dibac” pada Bab 3, “DEPERTEMEN” pada halaman judul, dan tanggal pengesahan 2 Desember 2026.

## Putaran 2 — R10–R19

**Tujuan eksekusi:** periksa SRS dan bukti mitra, revisi hanya Bab 1, kompilasi, lalu lakukan pembacaan independen sampai bersih. Centang menandai kriteria revisi naskah yang telah diperiksa. Pengujian produk masih direncanakan.

| ID | Revisi dan definisi selesai | Subagen khusus | Bukti penyelesaian |
|---|---|---|---|
| [x] R10 | Pembaca dapat menjelaskan mengapa permintaan pindai berhasil sedangkan sesi lama belum tersimpan. | Ya, pemeriksa SRS | 1.1 memutus permintaan unggah sebelum penyimpanan pada uji terkontrol, lalu menjalankan pindai dan retry. Selang lima menit milik skenario, tanpa menetapkan interval firmware. UP-01–04, U-14. |
| [x] R11 | Kebijakan menerangkan urutan keputusan saat retag, penggunaan kembali kode, biaya kehilangan data pada grafik, serta pembaca bukti. | Ya, pemeriksa SRS | 1.1 dan 1.3 memisahkan profil peternak dari penelusuran basis data oleh penguji. Dua urutan penyimpanan mengikuti RK-01–04. |
| [x] R12 | Bedakan kebutuhan SRS, keterangan langsung mitra, temuan studi lain dan frekuensi lokal. | Ya, pemeriksa sumber | Pengguna mengonfirmasi populasi 80 dan belum pernah menggunakan sistem. Placeholder diminta untuk lokasi, ras, tanggal/media diskusi, praktik pencatatan, kebutuhan tiap jenis entri dan alasan. Wardhana §3.1/Tabel 1: kelompok 20 peternak kambing PE, pencatatan kertas/ingatan; lokasi spesifik uji tidak diketahui. |
| [x] R13 | Istilah dipahami pada penggunaan pertama, fungsi layanan dan bukti waktu dijelaskan, struktur 1.1–1.5 terjaga. | Tidak; audit teknis oleh pemeriksa SRS | 1.1 mengintegrasikan profil, tag, sesi, waktu ukur, unggahan, rekonsiliasi dan sesi tertahan. TB-03: rancangan 20 sampel/2 detik. PostgREST untuk unggah; Next.js pada sisi aplikasi. 1.3 menyebut DS3231, status jam dan toleransi yang masih terbuka. |
| [x] R14 | Lima pertanyaan dan tujuan dapat diperiksa satu per satu termasuk kiriman identik dan konflik. | Tidak | 1.2 dan 1.4: kelengkapan entri, atribusi dan indikator, keutuhan profil, bukti sesi tertahan, serta status/duplikasi/konflik. UP-03, RK-04 dan MT-04. |
| [x] R15 | Indikator riwayat dan penanda umur mendapat ruang lingkup eksplisit; MAE teratribusi ke perangkat. | Ya, pemeriksa evaluasi | PR-08/09 dan U-16–18 tercermin pada batasan dan tujuan 2. Angka ambang umur memerlukan acuan kelompok. MAE adalah konteks timbangan Lutfi. |
| [x] R16 | Cantumkan jumlah dan platform terkonfirmasi, target terukur, pilihan pengujian saat perangkat terlambat. | Ya, pemeriksa evaluasi | Satu peternakan, 80 ekor populasi, satu timbangan, Android. Satu identitas perangkat dan dua profil pada uji terkontrol. Target satu bobot per sesi layak, nol tambahan akibat retry. Jumlah hewan uji, ulangan skenario dan kiriman ulang per sesi belum ditentukan. Pengirim uji mendukung uji layanan sebelum integrasi fisik. |
| [x] R17 | Status dan akses SRS jelas dan sesuai pedoman. | Tidak | Pengguna menyatakan tidak ada izin khusus lampiran. Dokumen pendamping tersedia sebagai [SRS](docs/requirements/srs-penimbangan-domba.pdf). Parameter lapangan akan disepakati sebelum uji. |
| [x] R18 | Roadmap institusi didukung sumber paginasi yang tepat dan dihubungkan ke penggunaan sensor. | Ya, pemeriksa sumber | Draf roadmap DIKE 2023–2027, Tabel 4.1 pada halaman cetak 22 (PDF hlm. 29), diverifikasi terhadap dokumen departemen. Konteks peternakan sudah didukung Dtreo dan Wardhana. |
| [x] R19 | Bab 1 bersih, istilah konsisten, masalah lintas bab dicatat. | Tidak | Hasil render halaman cetak 1–7 diperiksa; sitasi dan rujukan terselesaikan. Tindak lanjut luar lingkup meliputi pengulangan kepanjangan IoT/RFID, empat rumusan pada Bab 3, judul/NIM, intisari/abstract, tanggal pengesahan dan dua salah ketik di log awal. |

### Log pembacaan independen putaran 2

| Temuan | Lokasi, tindakan dan definisi selesai | Subagen khusus | Status |
|---|---|---|---|
| T05 | 1.1: perbaiki perintah LaTeX keliru dan nyatakan unggah gagal sebelum keputusan tersimpan. Naskah harus dapat dikompilasi dan urutannya dapat diterangkan pembaca. | Ya, penguji | Terverifikasi |
| T06 | 1.2 dan 1.4: samakan nama penanda bobot di bawah acuan umur dan uji keputusan serta alasan penahanan pada retry, selain jumlah bobot resmi. | Ya, penguji | Terverifikasi |
| T07 | 1.1: bedakan durasi lima menit dari urutan kejadian. Pembaca harus mengenali durasi sebagai pilihan penguji. | Ya, penguji | Terverifikasi |
| Audit akhir | Penguji independen membaca ulang seluruh naskah setelah T07. Tidak ada temuan baru. XeLaTeX–BibTeX–XeLaTeX dua kali berhasil, halaman fisik PDF 7–13 diperiksa. | Ya, penguji | Lulus |

**Isian penulis menjelang penyerahan.** Lengkapi placeholder sesuai catatan diskusi. Konfirmasi jumlah domba uji dari populasi 80, jumlah pelaksanaan tiap skenario, jumlah kiriman ulang per sesi, dan parameter perangkat sebelum uji lapangan. Populasi dan ukuran sampel memiliki makna berbeda.


## Putaran 3 — R20–R29

## Instruksi Goal Mode

> Simpan Putaran 3 di `chapter1_revision.md`, lalu kerjakan R20–R29. Catat bukti untuk setiap definisi selesai. Gunakan spesifikasi dan rancangan internal untuk memeriksa perilaku sistem. Hapus penyebutan SRS dari proposal dan gunakan istilah yang langsung menjelaskan aturan, alur, atau skenario uji yang dimaksud. Kompilasi proposal, periksa hasil PDF, dan minta penguji independen membaca Bab 1 dari awal. Catat dan selesaikan setiap temuan baru. Ulangi sampai satu pembacaan penuh tidak menemukan masalah baru dalam lingkup.

## Daftar revisi dan definisi selesai

| ID | Revisi | Definisi selesai | Subagen khusus |
|---|---|---|---|
| [x] R20 | Jadikan rencana penjualan domba sebagai alasan praktis pengelolaan RFID. Jelaskan bahwa peternak dapat melepas tag dari domba yang akan dijual dan memakai tag tersebut pada domba lain. Gunakan kondisi tag rusak sebagai alasan penggantian A ke B dalam skenario uji. | Pembaca memahami manfaat pelepasan dan penggunaan kembali tag saat penjualan. Penugasan lama berakhir, penugasan baru tercatat, dan riwayat domba asal tetap tersimpan. Skenario penggantian dan contoh penjualan masing-masing memiliki alasan yang jelas. | **Ya.** Pemeriksa aturan penugasan tag. |
| [x] R21 | Jelaskan dasar kebijakan penahanan bobot. Waktu ukur dari jam perangkat dibandingkan dengan waktu mulai dan akhir penugasan dari server. Penggantian tag dapat tersimpan ketika keputusan atas sesi sedang diproses. Prototipe memakai penugasan yang masih aktif pada saat keputusan sebagai batas pencatatan, dengan alur konfirmasi manual yang belum tersedia. | Naskah menjelaskan bahwa satu interval historis dan waktu ukur yang tepercaya dapat menunjuk profil asal meski kode tag dipakai kembali. Alasan kebijakan mencakup keandalan dua sumber waktu, konsistensi urutan transaksi, dan keterbatasan konfirmasi. Pembaca mengetahui bahwa peternak dapat melihat bobot pada LCD sementara bobot tersebut belum tentu tampil di grafik. Pemberitahuan alasan penahanan kepada peternak disebut sebagai pengembangan lanjutan. | **Ya.** Pemeriksa aturan penugasan dan rekonsiliasi. |
| [x] R22 | Bedakan tiga kejadian dalam skenario. Setelah koneksi pulih, penguji menggagalkan percobaan unggah pertama sebelum layanan menyimpan sesi. Pemindaian berhasil melalui layanan awan yang sama dan peternak mengganti A dengan B. Percobaan berikutnya menjadi **unggahan pertama yang berhasil tersimpan** dan hasilnya ditahan. Penguji kemudian menghilangkan tanda terima setelah penyimpanan dan memeriksa pengiriman ulang identik. | Skenario menunjukkan dengan jelas kapan rekaman dan keputusan pertama kali ada. Hapus jeda lima menit dan gunakan urutan kejadian yang dikendalikan penguji. Kiriman identik setelah tanda terima hilang mempertahankan bukti, keputusan, alasan penahanan, dan jumlah bobot resmi. Sertakan rujukan Bab 3 untuk kasus sesi layak yang dikirim bersamaan dan harus menghasilkan tepat satu bobot resmi. | **Ya.** Pemeriksa integrasi yang sama dengan R21. |
| [x] R23 | Perjelas waktu ukur dan tanggung jawab layanan. Sebutkan DS3231 sebagai sumber waktu pengukuran, waktu server sebagai acuan penugasan, dan kebutuhan menyamakan acuan waktu. Gunakan kategori deskriptif *tepercaya* dan *meragukan*, misalnya ketika status jam tidak memadai atau selisih waktu melampaui toleransi yang akan ditetapkan. Jelaskan fungsi PostgREST, Next.js, dan rekonsiliasi di sisi server. | Pembaca dapat membedakan waktu pengukuran, waktu penerimaan, dan waktu penugasan. Naskah menjelaskan dampak waktu ukur meragukan terhadap pencatatan. Nama teknis status, cara kalibrasi, nilai toleransi, serta lokasi atau pemicu implementasi rekonsiliasi mengikuti keputusan yang sudah didokumentasikan. Rincian yang masih terbuka dinyatakan demikian. | **Ya.** Pemeriksa integrasi. |
| [x] R24 | Pertahankan lima pertanyaan penelitian. Rumusan 3 menilai keutuhan riwayat dan ketepatan profil setelah tag berubah. Rumusan 4 menilai proporsi sesi tertahan yang bukti dan alasannya dapat ditemukan, serta jumlah salah kait. Rumusan 5 menilai respons terhadap kiriman berulang dengan ID sesi yang sama. | Lima tujuan berpasangan dengan lima rumusan. Untuk RQ3–5, penguji melaporkan **jumlah hasil benar dari total percobaan dan bentuk kegagalan**. Kegagalan meliputi bobot lama hilang, bobot masuk ke profil yang keliru, bukti atau alasan hilang, bobot ganda, serta bukti awal tertimpa. RQ5 memiliki dua kondisi uji karena ID yang sama dapat membawa isi identik atau isi yang berkonflik. Kedua kondisi memiliki hasil yang diharapkan sendiri. | **Tidak.** Penulis menyusun rumusan dan tujuan. Penguji independen memeriksa pasangannya. |
| [x] R25 | Keluarkan penanda bobot menurut umur dari rumusan, tujuan, dan evaluasi inti. Tempatkan sebagai pengembangan lanjutan yang memerlukan acuan kelompok yang layak. Pertahankan persentase perubahan dan PBBH dalam cakupan riwayat bobot. | Bab 1 dan bagian terkait di Bab 3 konsisten menempatkan penanda umur di luar evaluasi inti. Rumusan dan tujuan kedua tetap mencakup keluaran riwayat bobot yang benar-benar dinilai. | **Ya.** Pemeriksa keselarasan Bab 1 dan Bab 3. |
| [x] R26 | Ringkas Batasan Masalah. Jelaskan definisi bobot resmi dan aturan penahanan dalam Latar Belakang. Tempatkan rancangan uji sementara pada satu paragraf penutup batasan. Gunakan *penulis* dan *rekan tim* untuk pembagian evaluasi. | Batas mencantumkan satu peternakan dengan populasi 80 ekor, satu timbangan, dan Android. **Lima domba** direncanakan untuk integrasi lapangan. Uji terkendali memakai **tiga pelaksanaan dari awal per skenario** serta **tiga kiriman ulang per sesi** pada kasus yang relevan. Angka tersebut dinyatakan sebagai rencana awal. Tuliskan bahwa pengujian berskala kecil mendukung pemeriksaan alur pada konfigurasi yang diuji. MAE dilaporkan sebagai konteks kinerja perangkat rekan tim. Pengirim uji menjadi cadangan untuk evaluasi perangkat lunak jika timbangan terlambat. | **Ya.** Pemeriksa rancangan evaluasi. |
| [x] R27 | Padatkan alur Latar Belakang. Perkenalkan istilah ketika pembaca membutuhkannya, hapus rincian 20 sampel dalam dua detik dari Bab 1, dan perjelas rujukan antarkalimat. Tutup dengan dua kalimat yang menyatakan celah dan respons penelitian. Rapikan pengutipan roadmap DIKE. | Uraian bergerak dari kebutuhan pencatatan per domba, penjualan dan penugasan tag, ke risiko unggahan tertunda. Pernyataan celah dibatasi pada penelitian yang ditinjau. Kalimat berikutnya menyatakan kontribusi proyek. Rujukan roadmap menyebut dokumen DIKE dan status drafnya dengan jelas, sehingga pembaca tidak mengiranya sebagai Tabel 4.1 proposal. | **Tidak.** |
| [x] R28 | Sesuaikan Manfaat dengan cara evaluasi dan hapus penyebutan SRS dari seluruh proposal. Ganti penyebutan itu dengan uraian aturan atau skenario yang relevan, termasuk pada bagan Bab 3. | Manfaat peternak dinyatakan sebagai kegunaan yang diharapkan dari profil dan riwayat bobot. Penelusuran bukti tertahan dilaporkan sebagai hasil yang diperiksa penguji. Pencarian pada sumber LaTeX, daftar pustaka, bagan, dan PDF akhir menunjukkan proposal bebas dari kepanjangan, singkatan, judul, dan tautan SRS. | **Tidak.** |
| [x] R29 | Kompilasi dan audit naskah setelah revisi. Pertahankan placeholder lapangan yang diminta. Gunakan aturan penandaan revisi proyek untuk Bab 1. Jika cuplikan perubahan memuat penyebutan SRS, catat perubahannya di log agar versi lama tidak muncul di PDF. | Proposal terkompilasi dan seluruh halaman Bab 1 diperiksa. Lima rumusan, lima tujuan, batas uji, dan pernyataan manfaat selaras. Seluruh temuan putaran baru dicatat dan satu pembacaan penuh terakhir tidak menghasilkan temuan baru dalam lingkup. | **Ya.** Penguji independen yang membaca Bab 1 sebelum melihat konteks proyek. |

## Log dan pemeriksaan akhir

- Untuk setiap butir, simpan bukti berupa lokasi naskah, aturan internal yang diperiksa, atau halaman PDF. Centang setelah definisi selesai terpenuhi.
- Pada putaran pertama, minta penguji menjelaskan kembali alasan pengelolaan tag saat domba dijual, alasan sesi lama ditahan, dan perbedaan unggahan pertama yang tersimpan dengan kiriman ulang setelah tanda terima hilang. Minta ia memeriksa pula ejaan, transisi, definisi saat pertama dipakai, dan keselarasan rumusan dengan tujuan.
- Catat setiap temuan dengan **ID, putaran, lokasi, masalah, perbaikan, definisi selesai, kebutuhan subagen khusus, bukti, dan status**. Perbaiki temuan, kompilasi ulang, dan baca kembali seluruh Bab 1 sampai satu putaran bersih.
- Pertahankan placeholder rincian peternakan dan wawancara yang akan Anda isi sendiri. Catat bahwa angka uji merupakan rencana sementara dan frekuensi kejadian di kandang belum tersedia karena mitra belum pernah memakai sistem ini.


### Bukti Putaran 3

| ID | Bukti |
|---|---|
| R20 | Bab 1.1 menjelaskan lepas tag fisik, pencatatan pelepasan, penugasan baru pada domba lain, dan riwayat yang tetap tersimpan. Skenario penimbangan menggunakan kerusakan tag setelah pengukuran. Pemeriksa teknis mencocokkan TG-06 dan U-07. |
| R21 | Bab 1.1 membedakan pencocokan historis, perbedaan jam, urutan transaksi dan keterbatasan konfirmasi manual. Sesi lengkap tertahan tersimpan bersama alasan. Grafik dan indikator memakai bobot resmi. Pemberitahuan kepada peternak menjadi pengembangan lanjutan. RK-01–04. |
| R22 | Bab 1.1 membedakan percobaan gagal, unggahan pertama yang tersimpan, dan kiriman identik karena bukti simpan hilang. Gambar urutan Bab 3 dirujuk khusus pada penggantian tag dan unggahan tertunda. Target dua kiriman serentak disebut di Bab 1. UP-01–04, U-09, U-14. |
| R23 | Bab 1.1 menjelaskan DS3231, waktu penugasan, waktu penerimaan, serta tiga status jam dari rancangan basis data. Toleransi dan pemicu integrasi masih terbuka. Peran Next.js, PostgREST dan transaksi PostgreSQL diperiksa pada rancangan internal. |
| R24 | Bab 1.2 dan 1.4 memiliki lima pasang rumusan–tujuan. Penyebut RQ4 mencakup semua sesi lengkap yang pertama kali tersimpan setelah penugasan ditutup. Bukti, alasan, salah profil, duplikasi dan konflik memiliki ukuran atau kondisi kegagalan tersendiri. |
| R25 | Bab 1.3 dan Bab 3.2.3 menempatkan penanda bobot menurut umur sebagai pengembangan lanjutan. Skenario acuan umur dikeluarkan dari evaluasi inti. Persentase perubahan dan PBBH tetap dinilai. |
| R26 | Bab 1.3 memuat lima domba lapangan, tiga ulangan dari kondisi awal, dan tiga kiriman ulang pada skenario relevan sebagai rencana awal. MAE menjadi konteks perangkat dan pengirim uji menjadi cadangan untuk evaluasi perangkat lunak. |
| R27 | Bab 1.1 memakai urutan kebutuhan pencatatan, penugasan tag, pencatatan bobot, risiko unggah dan celah studi yang ditinjau. Rujukan draf DIKE memakai halaman dokumen, tanpa nomor tabel yang bertabrakan dengan Gantt. |
| R28 | Bab 1.5 menyatakan manfaat yang diharapkan dan hasil yang diperiksa penguji. Penyebutan dokumen spesifikasi yang sebelumnya terdapat di Latar Belakang, Batasan, Manfaat, serta uraian dan bagan awal Bab 3 dicatat di sini dan dikeluarkan dari naskah, termasuk dari sorotan versi lama. |
| R29 | PDF hasil XeLaTeX–BibTeX–XeLaTeX dua kali. Halaman fisik 7–15 diperiksa, rujukan terselesaikan, placeholder mitra tersedia, dan pembacaan penuh terakhir menghasilkan nol temuan dalam lingkup Bab 1. |

### Temuan penguji independen

| ID | Putaran | Lokasi dan masalah | Tindakan dan definisi selesai | Subagen khusus | Bukti dan status |
|---|---|---|---|---|---|
| T08 | 1 | 1.1, langkah pelepasan dan masa simpan antrean tersirat. | Sebutkan pelepasan melalui profil dan antrean hingga bukti simpan diterima. | Ya, penguji independen | 1.1, TG-06 dan UP-04. Selesai. |
| T09 | 1 | 1.1, definisi dan rujukan uji serentak kurang tepat. | Definisikan bobot resmi sebelum skenario, gunakan istilah bukti simpan, dan rujuk gambar hanya untuk penggantian serta unggahan tertunda. | Ya, penguji independen | 1.1. Selesai. |
| T10 | 1–2 | 1.2–1.4, penyebut RQ4 dan tujuan 4 berbeda. | Hitung seluruh sesi lengkap pada kondisi uji, termasuk sesi yang gagal ditahan. Rapikan uraian ulangan dan istilah penanda. | Ya, penguji independen | 1.2–1.4. Selesai. |
| Audit | 3 | Seluruh Bab 1. | Penguji membaca versi aktif secara penuh setelah koreksi T10. | Ya, penguji independen | Nol temuan baru dalam lingkup. Lulus. |

Tindak lanjut Bab 3 di luar lingkup Putaran 3 meliputi penyebutan empat rumusan pada analisis kebutuhan, pembagian atribusi rekonsiliasi pada tabel teknologi, dan eksplisitasi dua kiriman identik sesi layak pada uraian pengujian serentak.
