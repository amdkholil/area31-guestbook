# Tasks

## 1. Dependency dan database

- [x] 1.1 Tambahkan `sqflite`, `path`, dan `video_player`, lalu jalankan `fvm flutter pub get`; verifikasi dependency ter-resolve.
- [x] 1.2 Tambahkan `sqflite_common_ffi` sebagai dev dependency untuk pengujian repository; verifikasi test dapat membuka database in-memory.
- [x] 1.3 Buat schema SQLite `carousel_items` dan `carousel_meta`, plus repository untuk upsert, list berurutan, delete, dan last-sync metadata; verifikasi dengan unit test repository.

## 2. Model dan parser

- [x] 2.1 Buat model `CarouselItem` dan parser JSON `count`/`results` dengan validasi field wajib dan `media_type`; verifikasi dengan unit test untuk item valid, field hilang, dan tipe tidak didukung.
- [x] 2.2 Verifikasi urutan `results` dipertahankan oleh parser dan repository; verifikasi dengan unit test.

## 3. API service

- [x] 3.1 Buat `CarouselApiService` yang memanggil `GET /api/kiosk/carousel` dengan Bearer token dari `AuthService`; verifikasi dengan test HTTP mock untuk respons sukses.
- [x] 3.2 Tambahkan retry sekali setelah refresh saat `401` dan pertahankan cache saat fetch gagal; verifikasi dengan test mock untuk 401 dan error jaringan.

## 4. Media downloader

- [x] 4.1 Buat downloader media ke `app_support/carousel` dengan file `.tmp`, rename atomik, validasi tipe/ukuran maksimal 100 MB, dan nama file berbasis id + hash `updated_at`; verifikasi dengan unit test file dan content-type.
- [x] 4.2 Tambahkan pembersihan file orphan setelah sync; verifikasi dengan unit test bahwa file tanpa metadata dihapus dan file yang masih dipakai dipertahankan.

## 5. Sync service

- [x] 5.1 Buat `CarouselSyncService` untuk snapshot reconciliation: item baru/berubah diunduh, item sama dipertahankan, item hilang dihapus; verifikasi dengan unit test fake API/downloader/repository.
- [x] 5.2 Pastikan fetch gagal tidak menghapus data, unduhan item baru gagal dilewati, dan unduhan item lama gagal mempertahankan file lama; verifikasi dengan unit test skenario kegagalan.
- [x] 5.3 Tambahkan flag anti-sync-ganda dan `last_sync_at`; verifikasi dengan unit test bahwa sync kedua tidak berjalan saat sync pertama aktif.

## 6. Provider dan lifecycle

- [x] 6.1 Tambahkan provider Riverpod untuk repository dan daftar item carousel; verifikasi `fvm flutter analyze`.
- [x] 6.2 Hubungkan sync ke startup, `AppLifecycleState.resumed`, dan timer 1 jam; verifikasi `fvm flutter analyze` dan test scheduler dengan waktu palsu.

## 7. Home carousel

- [x] 7.1 Ganti `_slides` statis di Home dengan data provider; tampilkan slide fallback `assets/img/slide-1.png` saat kosong; verifikasi `fvm flutter analyze`.
- [x] 7.2 Render image dari `Image.file` dan video dari `VideoPlayerController.file` dengan autoplay/muted/loop hanya pada slide aktif; verifikasi `fvm flutter analyze`.
- [x] 7.3 Hentikan dan dispose controller video saat pindah slide atau app background; verifikasi dengan pembacaan lifecycle dan `fvm flutter analyze`.

## 8. Verifikasi

- [x] 8.1 Jalankan `fvm dart format`, `fvm flutter analyze`, seluruh unit test carousel, dan `openspec validate "add-kiosk-carousel-sync" --strict`; verifikasi semuanya lulus.
- [x] 8.2 Build `fvm flutter build apk --debug` dan `--release`; verifikasi kedua APK berhasil dibuat.

## Workflow follow-up

- Uji endpoint nyata dan signed S3 URL di perangkat.
- Uji offline: matikan jaringan, pastikan carousel lama tetap tampil.
- Uji video autoplay/muted/loop dan perpindahan slide.
- Uji sync 1 jam, resume, dan pencegahan sync ganda.
- Verifikasi file orphan terhapus dan storage tidak membengkak.
- Arsipkan change setelah verifikasi perangkat selesai.
