# Design

## Context

Lihat `proposal.md` untuk motivasi dan `specs/` untuk perilaku yang diharapkan.

Kondisi kode saat ini:

- Check-in memakai `image_picker` (`scan_widget.dart`) yang membuka aplikasi kamera OS, sehingga tidak ada preview yang bisa di-overlay.
- Check-out belum memotret apa pun; `CheckOutPage` sudah ada tetapi tidak pernah dibuka.
- `photo` dan `homeScaned` adalah provider global yang sudah dipakai `CheckInPage` dan `CheckOutPage`.
- `HomeService.checkin()` mengirim `photo_data`; `HomeService.checkout()` belum.
- Android `minSdk 23`, permission kamera sudah ada. iOS deployment target 11.0 dan belum punya `NSCameraUsageDescription`.

## Goals / Non-Goals

**Goals:**

- Satu halaman capture yang dipakai check-in dan check-out.
- Preview kamera in-app dengan kotak wajah, badge status, dan fokus wajah terbesar.
- Capture hanya aktif saat ada wajah valid; foto yang dikirim bebas overlay.
- Check-out mengirim foto melalui `photo_data` tanpa perubahan skema backend.

**Non-Goals:**

- Face recognition, identitas, embedding, atau liveness/anti-spoofing.
- Auto-capture.
- Perubahan backend atau migrasi database.
- Menyatukan stack QR scanner dengan kamera capture pada perubahan ini.

## Decisions

### Satu `FaceCapturePage` untuk dua mode

`FaceCapturePage(mode: checkIn|checkOut)` mengembalikan `File?` melalui `Navigator.pop`. Check-in dan check-out memakai komponen yang sama; perbedaan hanya judul/teks tombol. Alternatif route bernama dengan argumen ditolak karena `AppRoute.router` saat ini hanya memetakan `BuildContext` tanpa argumen.

### `camera` + `google_mlkit_face_detection`

Kamera in-app memakai plugin `camera`. Deteksi memakai ML Kit on-device dengan `enableTracking`, `performanceMode: fast`, dan klasifikasi/landmark/contour dimatikan agar ringan. Alternatif `face_camera` tidak dipilih karena kontrol lifecycle dan transformasi koordinat lebih terbatas.

### Format frame per platform

- Android: `ImageFormatGroup.yuv420`, lalu konversi manual YUV420 → NV21 sebelum dikirim sebagai `InputImageFormat.nv21`.
- iOS: `ImageFormatGroup.bgra8888`, lalu `InputImageFormat.bgra8888`.

Permintaan NV21 langsung ke CameraX tidak dipakai karena sebagian perangkat tetap mengirim YUV420 atau gagal mengonversi. Konversi manual menangani tiga plane, row stride, dan pixel stride. Frame yang benar-benar tidak didukung dilewati dan dicatat di log debug.

### Rotasi, skala, dan mirroring

`InputImage` diberi rotasi dari `sensorOrientation` + `DeviceOrientation`. Ukuran gambar upright ditukar untuk rotasi 90/270. Kotak ML Kit dipetakan ke ukuran preview memakai `BoxFit.cover` (skala maksimum + offset tengah).

Preview kamera depan sudah di-mirror oleh platform (CameraX dan AVFoundation). Karena itu preview tidak di-flip lagi; hanya koordinat kotak yang dicerminkan pada sumbu X agar mengikuti preview. Flip tambahan pada preview menyebabkan koordinat kotak terbalik.

### Wajah valid, wajah utama, dan hysteresis

- Wajah valid = bounding box melewati ambang ukuran minimum (sekitar 10% lebar gambar upright).
- Wajah utama = wajah valid dengan area terbesar.
- Perpindahan wajah utama memakai hysteresis 500 ms: wajah lain harus konsisten menjadi terbesar sebelum menggantikan wajah utama. Jika wajah utama hilang, wajah terbesar langsung menggantikan.
- Badge dan tombol capture mengikuti keberadaan wajah valid, bukan jumlah kotak mentah.

### Overlay sebagai UI, bukan bagian foto

Kotak dan label digambar oleh `CustomPainter`. `takePicture()` menghasilkan foto kamera asli, sehingga overlay tidak ikut terkirim. Ini menjaga bukti visual tetap bersih dan menghindari kebutuhan pengolahan gambar tambahan.

### Reuse state dan payload

Check-in dan check-out sama-sama mengisi `homeScaned` dan `photo`, lalu membuka halaman konfirmasi masing-masing. `HomeService.checkout(nomorvisit, photo)` menambahkan `photo_data` base64, meniru `checkin`. Backend tidak berubah.

### Resolusi dan performa

Preview memakai `ResolutionPreset.high` (720p) dengan audio dimatikan. Deteksi diproses satu frame pada satu waktu; frame baru dilewati saat proses sebelumnya belum selesai. Ini menjaga tablet kiosk tetap responsif; kualitas foto masih memadai untuk bukti kunjungan.

## Risks / Trade-offs

- **Koordinat kotak tidak presisi di perangkat tertentu** (rotasi/mirroring) → verifikasi di tablet target; transformasi diisolasi dalam satu helper agar mudah dikoreksi.
- **Performa rendah pada tablet lama** → mode `fast`, 720p, throttle satu frame, dan matikan fitur ML Kit yang tidak perlu.
- **Bentrok lifecycle dengan `qr_code_scanner`** → kamera capture hanya aktif saat halaman capture terbuka; stream dihentikan dan controller didispose saat keluar.
- **Foto check-in tertimpa foto check-out** → keputusan reuse `photo_data` sudah disepakati; jika audit membutuhkan keduanya, perlu field backend baru.
- **iOS belum siap** → target 11.0 di bawah kebutuhan ML Kit dan belum ada `NSCameraUsageDescription`; perubahan ini memprioritaskan Android dan menambahkan deskripsi permission iOS.
- **Tanpa perangkat fisik di lingkungan ini** → hanya `flutter analyze` dan `openspec validate` yang bisa dijalankan; verifikasi kamera nyata harus dilakukan di build perangkat.

## Migration Plan

1. Tambahkan dependency dan konfigurasi platform.
2. Tambahkan halaman/service/overlay tanpa mengubah alur lama.
3. Sambungkan check-in, lalu check-out, lalu payload `photo_data`.
4. Hapus jalur `image_picker` yang tidak terpakai.
5. Rollback: kembalikan `scan_widget.dart`, `home_service.dart`, dan `checkout_page.dart` ke versi sebelumnya; dependency kamera dapat dibiarkan tanpa efek selama tidak diimpor.

## Open Questions

- Apakah iOS benar-benar masuk scope rilis? Jika ya, deployment target dan pengujian perangkat iOS perlu disiapkan terpisah.
- Apakah backend benar-benar menimpa foto check-in saat check-out mengirim `photo_data`? Perilaku ini perlu dikonfirmasi ke pemilik backend.
