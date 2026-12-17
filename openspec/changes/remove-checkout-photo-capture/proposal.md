# Proposal

## Why

Check-out saat ini meminta staf mengambil foto wajah lalu membuka halaman konfirmasi foto sebelum mengirim status keluar, padahal backend menerima pembaruan status tanpa `photo_data`. Proses tambahan ini memperlambat tamu keluar dan berisiko menimpa foto check-in dengan foto check-out.

## What Changes

- Tombol **Check Out** di popup hasil pindai (tamu berstatus `in`) berwarna merah (`#DC2626`, teks putih) dan langsung memicu check-out saat ditekan.
- Menghapus alur face capture untuk check-out serta halaman konfirmasi `CheckOutPage`; setelah tombol ditekan, aplikasi mengirim `status: "out"` dan `checkout_at` (`yyyy-MM-dd HH:mm:ss`, waktu lokal perangkat) ke endpoint status tamu **tanpa** field `photo_data`.
- Selama permintaan berjalan, popup menonaktifkan aksi dan menampilkan indikator loading. Jika backend membalas selain `success out` atau permintaan gagal, aplikasi menampilkan pesan error, popup tetap terbuka, dan status tamu tetap `in`.
- Jika berhasil (`success out`), aplikasi menampilkan halaman sukses check-out lalu kembali ke Home.
- Menghapus `CheckOutPage`, route `/checkout`, dan `FaceCaptureMode.checkOut`; face capture tetap dipakai untuk check-in.
- **BREAKING** (kontrak spec): requirement `Pengambilan foto check-out` dihapus dan requirement `Pengiriman check-out` tidak lagi menyertakan `photo_data`.

## Capabilities

### New Capabilities

- (tidak ada)

### Modified Capabilities

- `visitor-check-out`: pengiriman check-out menjadi `status` + `checkout_at` tanpa `photo_data`; check-out dipicu langsung dari popup hasil pindai tanpa face capture dan tanpa halaman konfirmasi terpisah; requirement pengambilan foto check-out dihapus.

## Impact

- Kode: `lib/app/scan/scan_widget.dart`, `lib/app/home/home_service.dart`, `lib/app/checkout/checkout_page.dart` (dihapus), `lib/app/app.dart` (export), `lib/config/route.dart` (route `/checkout`), `lib/app/capture/face_capture_page.dart` (mode check-out).
- Backend: tidak ada perubahan skema; field `photo_data` tidak dikirim saat check-out.
- Spec: `openspec/specs/visitor-check-out/spec.md`.
- Versi/changelog aplikasi tidak termasuk change ini.
