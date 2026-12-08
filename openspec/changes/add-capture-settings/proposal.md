# Proposal

## Why

Overlay kotak wajah dan indikator visibilitas selalu tampil. Pada beberapa kondisi, staf mungkin menginginkan preview yang lebih bersih atau deteksi yang lebih ringan. Saat ini belum ada cara untuk mengatur keduanya, apalagi menyimpan pilihan tersebut untuk sesi berikutnya.

## What Changes

- Menambahkan menu **Pengaturan** di dropdown Home, tepat di atas Logout.
- Menambahkan modal dengan dua toggle:
  - tampilkan overlay wajah,
  - tampilkan status visibilitas wajah.
- Keduanya default aktif.
- Setting disimpan permanen memakai `shared_preferences`.
- Overlay OFF → kotak wajah tidak digambar; deteksi, badge, dan gating capture tetap berjalan.
- Visibility OFF → indikator disembunyikan, evaluasi pose dihentikan, dan detektor memakai mode `fast`.
- Visibility ON → evaluasi pose berjalan dan detektor memakai mode `accurate`.
- Tidak ada perubahan backend/API.

## Capabilities

### New Capabilities

- `capture-settings`: menu pengaturan, modal dua toggle, nilai default, dan persistensi preferensi tampilan face capture.

### Modified Capabilities

- `face-capture`: overlay kotak, evaluasi visibilitas, dan indikator visibilitas menjadi kondisional terhadap setting; mode detektor mengikuti status visibility.

## Impact

- **Dependensi:** tambah `shared_preferences`.
- **Kode:** `main.dart` memuat preferensi sebelum `runApp`; provider baru; menu/modal di `home_page.dart`; `FaceCapturePage` menerima flag tampilan; `FaceDetectionService` menerima mode `accurate`/`fast`.
- **Startup:** pembacaan preferensi menambah waktu inisialisasi kecil.
- **Perilaku:** setting hanya dapat diubah dari Home, sehingga nilai dibaca saat halaman capture dibuka.
- **Backend:** tidak berubah.
