# Tasks

## 1. Dependency dan service preferensi

- [x] 1.1 Tambahkan `shared_preferences` ke `pubspec.yaml`, jalankan `fvm flutter pub get`, dan verifikasi dependency ter-resolve.
- [x] 1.2 Buat `CaptureSettingsService` untuk load/save dua key boolean dengan fallback default aktif; verifikasi dengan `fvm flutter test test/capture_settings_test.dart`.

## 2. Provider dan startup

- [x] 2.1 Tambahkan `faceOverlayEnabled` dan `faceVisibilityEnabled` sebagai `StateProvider<bool>` default `true`; verifikasi `fvm flutter analyze`.
- [x] 2.2 Muat preferensi di `main.dart` sebelum `runApp` dan override kedua provider; verifikasi `fvm flutter analyze`.

## 3. Menu dan modal Home

- [x] 3.1 Tambahkan item `Pengaturan` di atas `Logout` pada menu Home; verifikasi `fvm flutter analyze`.
- [x] 3.2 Buat modal dengan dua `SwitchListTile`, terapkan perubahan langsung ke provider dan simpan ke storage; verifikasi `fvm flutter analyze`.
- [x] 3.3 Pastikan modal memakai tema gelap dan tombol Tutup berfungsi; verifikasi lewat pembacaan widget dan `fvm flutter analyze`.

## 4. Integrasi face capture

- [x] 4.1 Tambahkan parameter `faceOverlayEnabled` dan `faceVisibilityEnabled` ke `FaceCapturePage`; verifikasi `fvm flutter analyze`.
- [x] 4.2 Buat overlay kotak kondisional terhadap `faceOverlayEnabled`; verifikasi `fvm flutter analyze`.
- [x] 4.3 Buat evaluasi dan chip visibilitas kondisional; saat visibility OFF gunakan `FaceDetectorMode.fast`; verifikasi `fvm flutter analyze`.
- [x] 4.4 Teruskan nilai provider dari `PopupScan` ke `FaceCapturePage`; verifikasi `fvm flutter analyze`.

## 5. Verifikasi

- [x] 5.1 Jalankan format, `fvm flutter analyze`, seluruh unit test terkait, dan `openspec validate "add-capture-settings" --strict`; verifikasi semuanya lulus.
- [x] 5.2 Build ulang `fvm flutter build apk --debug`; verifikasi APK berhasil dibuat.

## Workflow follow-up

- Uji di device: toggle ON/OFF, tutup-buka aplikasi, dan pastikan nilai bertahan.
- Verifikasi overlay OFF tidak memengaruhi deteksi/badge/gating.
- Verifikasi visibility OFF menyembunyikan chip dan detektor kembali ringan.
- Arsipkan change setelah verifikasi perangkat selesai.
