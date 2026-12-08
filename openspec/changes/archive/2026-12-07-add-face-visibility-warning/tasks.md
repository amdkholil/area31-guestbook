# Tasks

## 1. Model dan detektor

- [x] 1.1 Ubah `FaceDetectionService` ke `FaceDetectorMode.accurate` dan tambahkan `yaw`, `pitch`, `roll` opsional ke `FaceCandidate` beserta pemetaan dari `Face`; verifikasi `fvm flutter analyze`.
- [x] 1.2 Perbarui unit test seleksi wajah yang ada agar tetap lulus dengan field pose baru; verifikasi `fvm flutter test test/face_selection_test.dart`.

## 2. Evaluasi visibilitas

- [x] 2.1 Buat `FaceVisibilityEvaluator` dengan isu cropping, terlalu jauh, menoleh, pitch, dan roll; verifikasi dengan `fvm flutter test test/face_visibility_test.dart`.
- [x] 2.2 Buat `FaceVisibilityController` untuk debounce 500 ms dengan waktu yang dapat disuntikkan; verifikasi dengan unit test yang sama.
- [x] 2.3 Tambahkan test untuk beberapa isu sekaligus dan reset saat wajah hilang; verifikasi seluruh test visibilitas lulus.

## 3. Integrasi UI

- [x] 3.1 Hubungkan evaluator dan controller ke `FaceCapturePage` saat wajah utama terdeteksi, dan reset saat tidak ada wajah; verifikasi `fvm flutter analyze`.
- [x] 3.2 Tampilkan indikator `Wajah terlihat penuh` / `Wajah terlihat sebagian` beserta semua alasan di bawah badge deteksi; verifikasi `fvm flutter analyze`.
- [x] 3.3 Pastikan tombol capture tetap aktif saat ada peringatan visibilitas; verifikasi lewat pembacaan kondisi `onPressed` dan `fvm flutter analyze`.

## 4. Verifikasi

- [x] 4.1 Jalankan format, `fvm flutter analyze`, seluruh unit test visibilitas/seleksi/transform, dan `openspec validate "add-face-visibility-warning" --strict`; verifikasi semuanya lulus.
- [x] 4.2 Build ulang `fvm flutter build apk --debug`; verifikasi APK berhasil dibuat.

## Workflow follow-up

- Uji di tablet kiosk dan tuning ambang 4%, 20%, 25°, 20°, 20°.
- Verifikasi badge dan indikator tidak berkedip saat wajah bergerak.
- Arsipkan change setelah verifikasi perangkat selesai.
