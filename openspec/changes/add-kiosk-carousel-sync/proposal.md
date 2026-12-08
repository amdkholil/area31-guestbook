# Proposal

## Why

Carousel Home saat ini masih statis dari aset gambar di dalam aplikasi, sehingga setiap perubahan konten memerlukan rilis aplikasi baru. Konten kiosk perlu dapat diperbarui dari backend, tetap tampil saat offline, dan tidak bergantung pada URL media yang bisa kedaluwarsa.

## What Changes

- Menambahkan pengambilan carousel dari `GET /api/kiosk/carousel` menggunakan Bearer token.
- Menyimpan metadata carousel dan media (image/video) ke penyimpanan lokal.
- Menampilkan carousel Home dari data lokal, bukan aset bawaan.
- Sinkronisasi otomatis saat startup, resume, dan setiap 1 jam selama aplikasi aktif.
- Response API diperlakukan sebagai snapshot: item baru/berubah diunduh, item yang hilang dihapus.
- Jika fetch gagal, data lokal tetap dipakai; jika unduhan media gagal, item lama dipertahankan.
- Mendukung `media_type` image dan video; video autoplay, muted, loop, hanya pada slide aktif.
- Menampilkan slide fallback `assets/img/slide-1.png` jika database lokal masih kosong.
- Tidak menjalankan sinkronisasi saat aplikasi tertutup (tanpa WorkManager).
- Menambahkan dependency database lokal dan pemutar video.

## Capabilities

### New Capabilities

- `kiosk-carousel`: pengambilan, penyimpanan lokal, sinkronisasi berkala, rekonsiliasi snapshot, unduhan media, dan tampilan carousel image/video di Home.

### Modified Capabilities

- Tidak ada.

## Impact

- **Kode:** Home carousel berubah dari aset statis menjadi data provider; service API, repository SQLite, downloader media, sync service, dan lifecycle timer baru.
- **Dependency:** `sqflite`, `path`, dan `video_player`.
- **API:** `GET /api/kiosk/carousel` dengan Bearer JWT; field `id`, `title`, `subtitle`, `media_type`, `media_url`, `updated_at`.
- **Penyimpanan:** metadata di SQLite; media di direktori aplikasi; signed URL hanya dipakai saat unduh.
- **Backend:** tidak ada perubahan kontrak selain endpoint yang sudah ditentukan.
- **Ukuran aplikasi:** bertambah karena native library SQLite/video player, tetapi media konten tidak lagi dibundel sebagai aset statis.
