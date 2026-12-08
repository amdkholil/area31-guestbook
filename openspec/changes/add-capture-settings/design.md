# Design

## Context

Lihat `proposal.md` dan `specs/` untuk motivasi/perilaku.

Kondisi saat ini:

- Menu Home hanya berisi Logout.
- `home_provider.dart` memakai `StateProvider` sederhana.
- `FaceCapturePage` selalu menampilkan overlay dan indikator visibilitas.
- `FaceDetectionService` selalu memakai mode `accurate`.
- Belum ada penyimpanan preferensi.

## Goals / Non-Goals

**Goals:**

- Dua preferensi tampilan yang persisten: overlay wajah dan visibilitas wajah.
- Default aktif.
- Overlay OFF hanya menyembunyikan kotak; deteksi, badge, dan gating tetap.
- Visibility OFF menyembunyikan indikator, menghentikan evaluasi, dan memakai detektor `fast`.
- Perubahan kecil, tanpa perubahan backend.

**Non-Goals:**

- Mengubah aturan capture, payload foto, atau backend.
- Menambah setting lain di luar dua toggle ini.
- Live-switch setting saat halaman kamera sedang terbuka.

## Decisions

### Persistensi dengan `shared_preferences`

Dua key boolean: `capture_face_overlay_enabled` dan `capture_face_visibility_enabled`. Nilai dibaca sebelum `runApp` dan dipakai sebagai override `StateProvider`. Jika key tidak ada atau pembacaan gagal, default `true`.

Alternatif `flutter_secure_storage` ditolak karena setting ini bukan data sensitif dan secure storage lebih berat.

### Provider sederhana

`faceOverlayEnabled` dan `faceVisibilityEnabled` tetap `StateProvider<bool>` agar konsisten dengan pola yang ada. `main.dart` meng-override nilai awalnya setelah memuat preferensi. Perubahan toggle langsung mengubah provider dan menulis ke storage.

### Modal diterapkan langsung

Modal memakai `showDialog` + dua `SwitchListTile`. Setiap perubahan langsung disimpan; tidak ada tombol Save. Tombol Tutup hanya menutup modal. Gagal menulis storage tidak membatalkan perubahan di sesi berjalan.

### Flag diteruskan ke halaman capture

`PopupScan` membaca kedua provider lalu meneruskan nilainya sebagai parameter `FaceCapturePage`. Halaman capture tidak perlu menjadi `ConsumerWidget`, lebih mudah diuji, dan setting hanya dibaca saat halaman dibuka.

### Overlay dan visibility independen

- Overlay OFF: `CustomPaint` kotak tidak dipasang. Deteksi wajah, badge, dan gating capture tetap berjalan.
- Visibility OFF: evaluator dan chip tidak aktif; `FaceDetectionService` dibuat dengan mode `fast`.
- Visibility ON: evaluator aktif dan detektor `accurate`.
- Keduanya OFF: hanya badge deteksi dan kontrol capture yang tersisa.

### Mode detektor ditentukan saat halaman dibuat

`FaceDetectionService` menerima flag `accurate`. Karena setting hanya dapat diubah dari Home, tidak perlu mengganti detektor saat kamera aktif; halaman berikutnya akan memakai mode yang sesuai.

## Risks / Trade-offs

- **Pembacaan preferensi menambah startup** → hanya dua key; dampaknya kecil.
- **Gagal menulis preferensi** → perubahan tetap berlaku di sesi berjalan; error ditelan agar tidak crash.
- **Mode fast saat visibility OFF** → deteksi lebih ringan tetapi yaw tidak diandalkan; konsekuensinya dapat diterima karena indikator memang dimatikan.
- **Setting tidak terlihat di halaman capture** → staf harus kembali ke Home untuk mengubah; sesuai kebutuhan.
- **Modal di atas dialog scan** → setting hanya dibuka dari Home, bukan dari popup scan, sehingga tidak ada tumpukan dialog yang rumit.

## Migration Plan

1. Tambah dependency dan service preferensi.
2. Tambah provider dan override di startup.
3. Tambah menu/modal Home.
4. Teruskan flag ke halaman capture dan buat overlay/visibility kondisional.
5. Rollback: hapus dua provider dan menu; halaman capture kembali selalu menampilkan overlay/indikator.

## Open Questions

- Tidak ada; label dan default sudah ditetapkan.
