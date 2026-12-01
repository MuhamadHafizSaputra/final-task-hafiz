# Basis data penimbangan dan pencatatan domba

Peternak membuka riwayat melalui `sheep_id`, yang tetap sama sepanjang umur profil. Saat ESP32 mengunggah hasil timbang, layanan menyimpan tag dan waktu asli dari alat. Hubungan ke domba baru terbentuk melalui keputusan rekonsiliasi. Dengan demikian, pemakaian kembali sebuah tag tidak memindahkan bobot terdahulu ke pemilik tag berikutnya.

[ERD lengkap untuk drawDB](sheep-recording.ddb) · [Skema PostgreSQL](schema.sql) · [Konteks proyek](../../project-handoff-context.md) · [SRS](../../requirements/srs-penimbangan-domba.tex)

![Enam tabel yang menghubungkan identitas, penimbangan dan keputusan resmi](identity-and-weighing.svg)

## Membaca ERD

Buka berkas `.ddb` melalui **File → Import** pada editor drawDB. Lima kelompok warna menyusun 16 tabel fisik. Klik sebuah tabel untuk membaca kolomnya. Penanda kunci menunjukkan PK dan garis menghubungkan kolom FK ke kunci yang dirujuk. Dua garis antara pasangan tabel yang sama dapat memiliki peran berbeda, misalnya induk dan pejantan. SQL memuat aturan rentang waktu, transaksi, serta tiga *view* untuk aplikasi.

| Kelompok | Tabel | Pertanyaan yang dijawab |
|---|---|---|
| Profil dan akses peternak | `farms`, `farm_members`, `sheep`, `age_references` | Siapa yang boleh membuka profil? Zona waktu dan acuan kelompok mana yang berlaku? |
| Catatan pemeliharaan | `health_records`, `feed_records`, `reproduction_records` | Kegiatan apa yang dicatat, pada domba mana, kapan terjadi, dan siapa pencatatnya? |
| Identitas RFID | `scan_requests`, `tag_assignments` | Permintaan mana yang dijawab timbangan? Siapa memasang atau melepas tag, dan kapan penugasan berlaku? |
| Perangkat dan penimbangan | `scales`, `weighing_batches`, `weighing_passes`, `weighing_samples` | Timbangan mana yang menghasilkan lintasan, apa bacaan mentahnya, dan sampel mana yang mendasari bobot akhir? |
| Rekonsiliasi dan evaluasi | `pass_decisions`, `upload_conflicts`, `trial_observations` | Mengapa bobot masuk riwayat atau ditahan? Apa perbedaan kiriman ulang dan apa yang diamati penguji? |

Dalam handoff, *sesi* dapat mencakup beberapa domba. Di SRS, *sesi penimbangan* adalah satu percobaan. Model memakai `batch_id` untuk kelompok pada satu timbangan dan `pass_id` untuk satu percobaan setelah tag terbaca. Kunci deduplikasi serta keputusan resmi selalu memakai `pass_id`. Seluruh waktu kejadian yang memiliki jam memakai `timestamptz`. Tanggal kegiatan pemeliharaan memakai `date`.

## Penugasan dan pemindaian RFID

Masa penugasan berbentuk `[starts_at, ends_at)`. Pada waktu efektif penggantian, tag baru sudah berlaku. Dua batasan eksklusi PostgreSQL mencegah periode tumpang tindih pada kode tag yang sama maupun pada domba yang sama. Setiap pemasangan memiliki ID penugasan tersendiri, termasuk pemasangan kembali tag lama pada domba yang sama.

1. Layanan memeriksa keanggotaan aktif pemohon serta kesamaan peternakan profil dan perangkat. Satu permintaan menyimpan perangkat tujuan, profil, pemohon, waktu kedaluwarsa serta ID penugasan yang terlihat sewaktu permintaan dibuat. Nilai kosong menunjukkan pemasangan pertama.
2. ESP32 terautentikasi hanya dapat menjawab permintaan untuk perangkatnya. Pembaruan bersyarat pada ID permintaan, perangkat, status sebelumnya, dan waktu server membatasi transisi `waiting → ready → scanned`. Status `busy`, `cancelled`, atau `expired` mengakhiri percobaan. Percobaan berikutnya memakai ID baru. Waktu saat perangkat siap dan saat tag terbaca tersedia untuk pengukuran latensi.
3. Saat peternak menekan **Simpan**, layanan memulai transaksi `READ COMMITTED`, mengunci baris peternakan (`FOR NO KEY UPDATE`) lalu permintaan, dan membaca ulang keanggotaan, profil, hasil pindai, serta penugasan aktif. Cocokkan ID penugasan dengan `expected_assignment_id`. Gunakan satu waktu efektif dari server setelah kunci diperoleh. Tutup penugasan lama jika ada, buat penugasan baru dari `scanned_tag`, isi `saved_assignment_id`, lalu komit. Jika salah satu langkah gagal, batalkan seluruh transaksi. Ulangan permintaan yang sudah tersimpan mengembalikan penugasan yang sama.
4. **Lepas tag** memeriksa hak dan ID penugasan aktif yang diharapkan dengan urutan kunci yang sama, lalu mengisi waktu akhir dan pelaku. Peternak dapat menyimpan pemasangan pertama atau penggantian tanpa membuat lintasan timbang.

## Penyimpanan, ulangan, dan keputusan resmi

`store_pass` merupakan fungsi penyimpanan internal. Adapter PostgREST memverifikasi identitas ESP32, memastikan batch terdaftar pada perangkat asal, menyeragamkan representasi angka, kode tag, satuan dan waktu untuk versi kontrak yang disepakati, lalu menyerahkan seluruh lintasan dalam satu transaksi. Untuk batch yang dibuka saat luring, adapter mendaftarkan batch dari identitas dan waktu pembukaan asli pada unggahan pertama. Kunci, penerimaan dan otorisasi adapter merupakan bagian kontrak implementasi.

| Kondisi saat transaksi selesai | Bukti dan respons untuk ESP32 | Pada profil |
|---|---|---|
| Sampel hilang, nomor di luar rentang, isi berbeda pada nomor yang sama dalam kiriman pertama, atau jendela tidak valid | Transaksi gagal. Perangkat mempertahankan salinan lokal untuk diperiksa atau dikirim ulang. | Belum ada hasil. |
| Kiriman lengkap dan waktu tepercaya | Server menyimpan seluruh sampel, tag asli, waktu ukur, bobot lokal, batas jendela inklusif, versi aturan dan bukti simpan. | Satu hasil resmi bila tepat satu penugasan pada waktu ukur masih aktif saat keputusan dibuat. |
| Kiriman lengkap dengan jam meragukan, tag tanpa pasangan, pasangan ambigu, atau penugasan sudah berakhir | Bukti simpan tetap tersedia. Keputusan menyebutkan alasan dan, untuk penugasan berakhir, ID penugasan historis. | Tidak menambah bobot. |
| Ulangan identik setelah respons hilang | Nomor sampel diurutkan sebelum penghitungan sidik data. Kunci lintasan diserialkan, kemudian layanan mengembalikan bukti simpan terdahulu. | Jumlah hasil dan pemiliknya tetap. |
| Isi berubah pada ID lintasan yang sudah tersimpan | Simpan bukti kiriman berbeda di `upload_conflicts`. Respons konflik membuat perangkat mempertahankan salinan yang disengketakan. | Bukti dan keputusan awal tetap berlaku. |

Pemeriksaan jumlah, nomor minimum, nomor maksimum, dan PK gabungan sampel memastikan semua nomor di antara kedua batas tersedia. Pemicu pada akhir transaksi mencatat tepat satu keputusan dan mengambil kunci peternakan yang sama dengan penggantian tag. API baru boleh meneruskan `receipt_id` sesudah komit berhasil. Selama perangkat luring, aplikasi hanya menampilkan status tertunda jika sudah menerima informasi tentang antreannya.

**Contoh U-07 dan U-14.** P0 resmi untuk domba D1 dengan tag A. P1 ditimbang memakai A saat luring. Peternak kemudian mengganti A dengan B pada D1 dan dapat memasang A pada D2. P2 memakai B dan menjadi resmi pada D1. Ketika P1 tiba, waktu ukurnya masih menunjuk penugasan A pada D1 yang sudah berakhir. P1 mendapat bukti simpan serta alasan `ended_assignment`. D1 menampilkan P0 dan P2, D2 tidak memperoleh P1, dan ulangan P1 mengembalikan bukti simpan semula. Jika P1 sudah resmi sebelum penggantian dikomit, P1 tetap menjadi bagian riwayat D1.

## Pemetaan ke kebutuhan aplikasi

| Kebutuhan | Cara membaca atau menulis |
|---|---|
| PR-01–05, AP-02 | Ketiga tabel catatan menyimpan profil, pelaku, tanggal kejadian, dan waktu pencatatan. Gabungkan dengan `UNION ALL` untuk riwayat, urutkan menurut tanggal kejadian, waktu pencatatan, lalu ID entri. Klien memakai satu UUID per tindakan simpan. Setelah konflik PK, layanan membandingkan pelaku, profil dan isi sebelum mengonfirmasi ulangan. Dua tindakan terpisah dapat mencatat isi identik. |
| Formulir U-01 | Pada kesehatan, `detail` memuat pengamatan, nama vaksin/obat atau uraian tindakan sesuai jenis. Jumlah obat dan pakan harus positif serta memiliki satuan bila diisi. Pada reproduksi, pemeriksaan kebuntingan memerlukan hasil dan kelahiran memerlukan total anak. Jumlah lahir hidup dapat kosong atau berada antara nol dan total. |
| PR-06–07 | Daftar dan grafik membaca `official_weights` dengan filter `sheep_id`, urutan `measured_at, pass_id`, dan satuan kg. Hasil merujuk masa penugasan yang disimpan pada keputusan. Pelepasan tag tidak menghapus bobot sebelumnya. |
| PR-08 | `weight_trends` mengambil dua hasil resmi terbaru menurut waktu ukur. Persentase dibulatkan satu desimal dan PBBH ke g/hari terdekat. Selisih hari memakai tanggal lokal peternakan. Kurang dari dua hasil menghasilkan nilai pembanding kosong. Dua waktu pada tanggal yang sama masih menghasilkan persentase. |
| PR-09 | `age_weight_assessments` mencocokkan umur saat bobot resmi terbaru diukur dengan rentang umur inklusif, rumpun dan jenis kelamin pada acuan aktif. Label muncul hanya untuk tanggal lahir pasti, satu acuan cocok, dan bobot di bawah batas. Hasil menyediakan alasan ketika belum dapat dinilai. Tim perlu meninjau sumber dan versi sebelum mengaktifkan acuan. |
| TB-01–06, MT-04–06 | SRS membatasi unggahan operasional pada lintasan dengan bobot lokal akhir. Percobaan ditolak, berakhir tanpa bobot, atau gagal ditulis ke microSD dicatat penguji dalam `trial_observations`. Referensi lokal dapat menunjuk berkas sampel yang berhasil diselamatkan. Penguji juga dapat memasangkan lintasan dengan bobot acuan, posisi kaki, dan jumlah peringatan. |

## Batas implementasi dan keputusan tim

Rancangan mengusulkan satu peternakan sebagai satu lingkup akses. Satu akun dapat menjadi anggota beberapa peternakan. Skema privat `sheep_recording` ditujukan untuk akses melalui layanan. Adapter aplikasi harus memverifikasi sesi, keanggotaan aktif dan kesamaan peternakan bagi semua profil, pejantan, pencatat, permintaan, dan perangkat yang terlibat. Batasi operasi perangkat ke pengambilan serta jawaban permintaan miliknya dan unggahan lintasan miliknya. Beri klien akses lewat operasi terotorisasi. Bukti asli, keputusan dan riwayat penugasan hanya dapat berubah melalui operasi yang ditetapkan.

Nama dan format pesan, metode autentikasi, keandalan jam, interval pindai, aturan stabilitas dan ambang evaluasi masih perlu disepakati Hafiz dan Lutfi. Versi aturan pada lintasan harus mengidentifikasi konfigurasi filter, kalibrasi dan pembulatan yang dipakai saat pengujian. Acuan bobot menurut umur tetap kosong sampai tersedia sumber yang ditinjau untuk kelompok mitra. Desain ini mencakup aplikasi peternak, perangkat dan evaluasi sesuai dua dokumen sumber.
