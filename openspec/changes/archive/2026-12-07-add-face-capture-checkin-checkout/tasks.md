# Tasks

## 1. Dependency dan konfigurasi platform

- [x] 1.1 Tambahkan dependency `camera` dan `google_mlkit_face_detection` ke `pubspec.yaml`, jalankan `fvm flutter pub get`, dan verifikasi dependency berhasil di-resolve serta `pubspec.lock` diperbarui.
- [x] 1.2 Tambahkan `NSCameraUsageDescription` ke `ios/Runner/Info.plist` dan verifikasi `AndroidManifest.xml` sudah memuat permission kamera serta `minSdk 23` tetap terpenuhi.

## 2. Komponen face capture

- [x] 2.1 Buat model `FaceCandidate` dan `FaceSelectionController` (wajah valid, wajah terbesar, hysteresis 500 ms), lalu verifikasi dengan unit test `fvm flutter test test/face_selection_test.dart`.
- [x] 2.2 Buat helper transformasi koordinat `FaceOverlayTransform` (rotasi, `BoxFit.cover`, mirroring kamera depan), lalu verifikasi dengan unit test `fvm flutter test test/face_overlay_transform_test.dart`.
- [x] 2.3 Buat `FaceDetectionService` dengan konversi frame Android NV21/iOS BGRA dan pemetaan rotasi, lalu verifikasi `fvm flutter analyze lib/app/capture`.
- [x] 2.4 Buat `FaceCapturePage` dengan lifecycle kamera, preview, overlay kotak, badge status, gating tombol capture, aksi ambil foto, dan pembatalan; verifikasi `fvm flutter analyze lib/app/capture`.

## 3. Integrasi check-in

- [x] 3.1 Ganti pemanggilan `ImagePicker` pada tombol Check In di `scan_widget.dart` dengan `FaceCapturePage`, isi `homeScaned` dan `photo`, lalu navigasi ke `/checkin`; verifikasi `fvm flutter analyze`.
- [x] 3.2 Pastikan `CheckInPage` tetap menampilkan foto hasil capture dan `HomeService.checkin` tetap mengirim `photo_data` beserta `checkin_at`; verifikasi `fvm flutter analyze`.

## 4. Integrasi check-out

- [x] 4.1 Ganti aksi check-out langsung di `PopupScan` dengan alur `FaceCapturePage` lalu navigasi ke `/checkout`; verifikasi `fvm flutter analyze`.
- [x] 4.2 Ubah `HomeService.checkout` agar menerima foto dan mengirim `photo_data` base64 bersama `status` dan `checkout_at`, lalu sesuaikan `CheckOutPage`; verifikasi `fvm flutter analyze`.

## 5. Verifikasi integrasi

- [x] 5.1 Jalankan `fvm dart format`, `fvm flutter analyze`, unit test face selection/transform, dan `openspec validate "add-face-capture-checkin-checkout" --strict`; verifikasi semuanya lulus.
- [x] 5.2 Coba `fvm flutter build apk --debug` untuk memvalidasi integrasi Gradle/ML Kit; catat hasilnya, termasuk jika gagal karena keterbatasan environment.

## Workflow follow-up

- Verifikasi manual di tablet Android target: izin kamera, preview, kotak wajah, badge, perpindahan wajah utama, capture check-in, capture check-out, dan payload `photo_data`.
- Konfirmasi ke pemilik backend apakah `photo_data` saat check-out menimpa foto check-in.
- Arsipkan change setelah review dan verifikasi perangkat selesai.
