# Proposal

## Why

Saat ini foto check-in diambil melalui aplikasi kamera bawaan OS, sehingga staf tidak mendapat panduan apakah wajah tamu sudah terdeteksi atau berada di posisi yang baik. Check-out bahkan belum memotret tamu sama sekali. Akibatnya kualitas bukti visual tidak konsisten dan tidak ada keseragaman antara check-in dan check-out.

## What Changes

- Menambahkan alur **face capture** dengan kamera in-app: preview langsung, deteksi wajah on-device, kotak per wajah, dan badge `Wajah terdeteksi` / `Wajah tidak terdeteksi`.
- Wajah terbesar menjadi acuan utama: kotak utama dibedakan, sementara wajah lain tetap ditandai sebagai wajah sekunder.
- Tombol capture aktif hanya ketika minimal satu wajah terdeteksi.
- Mengganti penggunaan `image_picker` pada check-in dengan alur face capture.
- Menambahkan langkah face capture pada check-out sebelum konfirmasi.
- Mengirim foto check-out melalui field `photo_data` yang sudah ada (tanpa perubahan skema backend).
- **Bukan** face recognition: tidak ada identifikasi nama atau pencocokan identitas.
- **Perubahan perilaku**: check-out kini memerlukan foto, sehingga alurnya bertambah satu langkah.

## Capabilities

### New Capabilities

- `face-capture`: kamera in-app dengan deteksi wajah real-time, overlay kotak, badge status, fokus wajah terbesar, dan aturan pengambilan foto.

### Modified Capabilities

- `visitor-check-in`: pengambilan foto check-in memakai alur face capture, bukan kamera OS.
- `visitor-check-out`: check-out memerlukan foto dan mengirim `photo_data` bersama status keluar.

## Impact

- **Kode:** alur check-in di `scan_widget.dart`, pengaktifan `checkout_page.dart`, penambahan payload foto di `home_service.dart`, serta komponen baru untuk halaman capture, service deteksi, dan overlay.
- **Dependensi:** `camera` dan `google_mlkit_face_detection` (deteksi on-device, tanpa pengenalan identitas).
- **Platform:** Android `minSdk 23` sudah memenuhi syarat dan permission kamera tersedia. iOS masih memakai deployment target 11.0 dan belum memiliki `NSCameraUsageDescription`, sehingga perlu penyesuaian bila iOS masuk scope.
- **Backend:** tidak ada perubahan kontrak; `photo_data` dipakai ulang. Jika backend hanya menyimpan satu foto per kunjungan, foto check-out akan menimpa foto check-in.
- **Privasi:** deteksi dilakukan di perangkat dan tidak menambah transmisi data. Foto tetap dikirim ke backend seperti perilaku check-in saat ini.
