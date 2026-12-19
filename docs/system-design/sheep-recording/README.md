# Basis data penimbangan dan pencatatan domba

Peternak membuka riwayat melalui `sheep_id`, yang tetap sama sepanjang umur profil. Saat ESP32 mengunggah hasil timbang melalui API Next.js, layanan menyimpan tag, sampel bernomor, dan waktu asli dari alat (`measured_at`, yaitu waktu sampel akhir jendela stabil `window_end_no`). Hubungan ke domba terbentuk melalui keputusan rekonsiliasi berbasis interval `[starts_at, ends_at)`. Dengan demikian, unggahan tertunda dari tag yang sudah dilepas tetap masuk ke pemilik penugasan saat pengukuran berlangsung, dan pemakaian kembali sebuah tag tidak memindahkan bobot terdahulu ke pemilik tag berikutnya.

[Skema PostgreSQL](schema.sql) · [Kontrak API](../api-contract.md) · [ERD untuk drawDB](sheep-recording.ddb) · [Konteks proyek](../../project-handoff-context.md) · [SRS](../../requirements/srs-penimbangan-domba.tex)

![Enam tabel yang menghubungkan identitas, penimbangan dan keputusan resmi](identity-and-weighing.svg)

## Struktur skema (`sheep_recording`)

Lima kelompok menyusun 16 tabel fisik dalam skema privat `sheep_recording` (diakses hanya oleh layanan server Next.js, bukan PostgREST publik). Seluruh relasi lintas entitas dijaga oleh kunci asing komposit `(farm_id, ...)` untuk mencegah kebocoran data lintas peternakan.

| Kelompok | Tabel | Pertanyaan yang dijawab |
|---|---|---|
| Profil dan akses peternak | `farms`, `farm_members`, `sheep`, `age_references` | Siapa yang boleh membuka profil dan apa nama/perannya? Apa status (`active`/`sold`/`deceased`), silsilah (`dam_id`/`sire_id`), zona waktu, dan acuan kelompok (opsional/Fase 2)? |
| Catatan pemeliharaan | `health_records`, `feed_records`, `reproduction_records` | Kegiatan apa yang dicatat, pada domba mana, kapan terjadi, siapa pencatatnya, dan apakah pernah disunting atau dihapus lunak (`deleted_at`)? |
| Identitas RFID | `scan_requests`, `tag_assignments` | Permintaan pindai aktif mana yang dijawab timbangan? Siapa memasang atau melepas tag, dan kapan interval `[starts_at, ends_at)` berlaku? |
| Perangkat dan penimbangan | `scales`, `weighing_batches`, `weighing_passes`, `weighing_samples` | Timbangan terautentikasi mana (`api_key_hash`) yang mengirim lintasan, berapa antrean tertunda yang terakhir dilaporkan, apa bacaan mentahnya, dan sampel mana yang mendasari bobot akhir? |
| Rekonsiliasi dan evaluasi | `pass_decisions`, `upload_conflicts`, `trial_observations` | Apakah bobot resmi (termasuk apakah penugasannya masih aktif saat keputusan), mengapa lintasan ditahan, apa perbedaan kiriman ulang, dan apa yang diamati penguji? |

Di SRS dan Proposal Bab 3, *sesi penimbangan* merujuk satu percobaan menimbang seekor domba (`pass_id`). `batch_id` bersifat opsional untuk mengelompokkan beberapa lintasan dalam satu kegiatan timbang; kunci deduplikasi dan keputusan resmi selalu memakai `pass_id` dan `scale_id` langsung pada `weighing_passes`. Seluruh stempel waktu memakai `timestamptz`, dan tanggal kegiatan pemeliharaan memakai `date`.

## Penugasan dan pemindaian RFID

Masa penugasan berbentuk `[starts_at, ends_at)`. Pada waktu efektif penggantian, tag baru sudah berlaku. Dua batasan eksklusi PostgreSQL mencegah periode tumpang tindih pada `(farm_id, tag_code)` maupun pada `sheep_id`, sehingga penugasan ambigu tidak dapat terbentuk secara konstruktif. Setiap pemasangan memiliki `assignment_id` tersendiri dan tidak dapat dihapus (`BEFORE DELETE` ditolak).

1. Layanan memeriksa keanggotaan aktif pemohon serta kesamaan `farm_id` antara profil, perangkat, dan penugasan yang diharapkan (`expected_assignment_id`). Batas waktu dua tahap mengikuti Proposal Bab 3: `ready_expires_at` (10–15 detik) untuk konfirmasi kesiapan ESP32 dan `scan_expires_at` (30–60 detik dari `ready_at`) untuk penyelesaian pindai. Indeks unik parsial `uq_scan_requests_active_scale` memastikan paling banyak satu permintaan aktif (`waiting`/`ready`) per timbangan.
2. ESP32 terautentikasi hanya dapat mengambil dan menjawab permintaan untuk `scale_id` miliknya melalui Next.js API. Transisi bersyarat `waiting → ready → scanned` (atau `waiting → busy`) dijaga waktu server. Status `busy`, `cancelled`, atau `expired` mengakhiri percobaan.
3. Saat peternak menekan **Simpan**, layanan memulai transaksi `READ COMMITTED`, mengunci baris peternakan (`FOR NO KEY UPDATE`) lalu permintaan pindai, memeriksa ulang keanggotaan, `expected_assignment_id`, dan ketersediaan `scanned_tag`. Satu waktu efektif server digunakan untuk menutup penugasan lama (jika ada) dan membuka penugasan baru secara atomik, lalu mengisi `saved_assignment_id`. Ulangan permintaan yang sudah tersimpan mengembalikan penugasan yang sama.
4. **Lepas tag** menggunakan urutan kunci yang sama untuk mengisi `ends_at` dan `removed_by`.

## Penyimpanan, ulangan, dan keputusan resmi

`store_pass(source_scale_id, evidence)` dipanggil oleh API Next.js setelah memverifikasi kredensial perangkat (`scales.api_key_hash`). Validasi kelengkapan, rentang sampel, kemotonikan `sampled_at`, dan kesesuaian `measured_at = sampled_at(window_end_no)` dijalankan **sebelum** pengecekan konflik `pass_id`, sehingga kiriman ulang yang rusak/terpotong ditolak sebagai error validasi (`400`) dan tidak mencemari `upload_conflicts`. Sidik data SHA-256 (`payload_digest`) dihitung dari bidang bertipe yang sudah dinormalisasi (`trim_scale` untuk `numeric`, UTC ISO-8601 mikrodetik untuk `timestamptz`), bebas dari perbedaan format JSON atau metadata transport.

| Kondisi saat transaksi selesai | Bukti dan respons untuk ESP32 | Pada profil |
|---|---|---|
| Sampel hilang, nomor di luar rentang, duplikat nomor berbeda nilai, `sampled_at` mundur, atau `measured_at` tidak cocok dengan `window_end_no` | Transaksi gagal (`400`). Tidak ada rekaman parsial maupun `receipt_id`. Untuk error validasi permanen, perangkat memindahkan berkas ke folder `/quarantine/` agar antrean FIFO tidak macet. | Belum ada hasil. |
| Kiriman lengkap, waktu tepercaya, dan tepat satu interval `[starts_at, ends_at)` cocok (baik masih aktif maupun sudah berakhir saat keputusan) | Server menyimpan lintasan, sampel, `receipt_id`, dan keputusan `outcome = 'official'` beserta flag audit `assignment_active_at_decision`. | Satu bobot resmi pada profil pemilik penugasan tersebut, diurutkan menurut `measured_at`. |
| Kiriman lengkap dengan `clock_status <> 'trusted'` atau `measured_at` di luar seluruh interval penugasan tag tersebut | Bukti simpan (`receipt_id`) tetap diberikan. Keputusan menyimpan alasan (`untrusted_clock`, `no_assignment`, atau `ambiguous_assignment`). | Tidak menambah bobot. |
| Ulangan identik setelah respons hilang | Kunci `pass_id` diserialkan (`pg_advisory_xact_lock`), sidik data cocok, dan layanan mengembalikan `receipt_id` semula. | Jumlah hasil dan pemiliknya tetap. |
| Isi berubah pada `pass_id` yang sudah tersimpan | Bukti kiriman berbeda disimpan di `upload_conflicts`. Respons `409 Conflict` membuat perangkat memindahkan salinan yang disengketakan ke `/quarantine/` tanpa menghapus bukti lokal. | Bukti dan keputusan awal tetap berlaku. |

Pemicu `complete_pass` pada akhir transaksi mengambil kunci baris peternakan yang sama dengan penggantian tag sehingga urutan komit antara penggantian tag dan kedatangan unggahan tertunda menghasilkan riwayat bobot yang identik (`RK-02`). Pemicu imutabilitas menolak `UPDATE`/`DELETE` pada `weighing_passes`, `weighing_samples`, dan `pass_decisions`.

**Contoh U-07 dan U-14.** P0 resmi untuk domba D1 dengan tag A. P1 ditimbang memakai A saat luring. Peternak kemudian melepas A dari D1, memasang B pada D1 (dan dapat memasang A pada D2), lalu menimbang P2 memakai B. Ketika P1 tiba setelah A berakhir, `measured_at` P1 berada dalam interval `[starts_at, ends_at)` penugasan A pada D1 dengan jam tepercaya. P1 mendapat `receipt_id`, `outcome = 'official'`, dan `assignment_active_at_decision = false`. Riwayat D1 menampilkan P0, P1, dan P2 menurut waktu ukur; D2 tidak menerima P1; dan ulangan P1 mengembalikan `receipt_id` semula tanpa menambah entri bobot.

## Pemetaan ke kebutuhan aplikasi

| Kebutuhan | Cara membaca atau menulis |
|---|---|
| PR-01–05, AP-02 | Ketiga tabel catatan menyimpan `farm_id`, profil, `recorded_by`, `event_date`, `recorded_at`, serta kolom audit sunting (`updated_at`/`updated_by`) dan hapus lunak (`deleted_at`/`deleted_by`). Gabungkan baris aktif (`deleted_at IS NULL`) dengan `UNION ALL`, gabungkan ke `farm_members.display_name` untuk menampilkan nama pencatat, urutkan menurut `event_date DESC, recorded_at DESC, entry_id DESC`. Klien memakai satu UUID per tindakan simpan untuk idempotensi ulangan. |
| PR-06–07 | Daftar dan grafik membaca `official_weights` dengan filter `sheep_id`, urutan `measured_at, pass_id`, dan satuan kg. Pelepasan tag atau perubahan status domba (`sold`/`deceased`) tidak menghapus bobot sebelumnya. |
| PR-08 | `weight_trends` mengambil dua hasil resmi terbaru menurut waktu ukur. Persentase dibulatkan satu desimal dan PBBH ke g/hari terdekat menurut zona waktu peternakan (`farms.time_zone`). |
| PR-09 (Opsional/Fase 2) | `age_weight_assessments` mencocokkan umur saat bobot resmi terbaru diukur dengan rentang umur inklusif, rumpun (tidak peka huruf besar/kecil), dan jenis kelamin pada acuan aktif. Dapat diverifikasi melalui simulasi (`U-18`) dan diaktifkan pada produksi setelah acuan mitra ditinjau. |
| TB-01–06, MT-04–06 | Percobaan lokal yang ditolak, timeout, atau gagal tulis microSD dicatat penguji dalam `trial_observations`. Status antrean tertunda yang diketahui perangkat dapat dilaporkan ke `scales.reported_queue_count` dan `queue_reported_at` saat heartbeat/polling. |

## Batas akses dan keamanan

Skema `sheep_recording` mencabut seluruh izin dari `PUBLIC`, `anon`, dan `authenticated`. Seluruh lalu lintas dari aplikasi seluler (JWT Supabase Auth → cek `farm_members.enabled`) dan ESP32 (`X-Device-Code` + `Authorization: Bearer <secret>` → cek `scales.api_key_hash`) harus melalui Next.js API.
