# Tasks

## 1. Service check-out

- [x] 1.1 Ubah `HomeService.checkout` di `lib/app/home/home_service.dart` menjadi `checkout(String nomorvisit)` yang mengirim payload `{"status": "out", "checkout_at": "yyyy-MM-dd HH:mm:ss"}` tanpa `photo_data`; verifikasi payload dengan inspeksi kode dan `fvm flutter analyze` (tanpa import/parameter foto yang tidak terpakai).

## 2. Popup check-out langsung

- [x] 2.1 Ubah tombol Check Out di `PopupScan` (`lib/app/scan/scan_widget.dart`) menjadi background `#DC2626` dengan teks/ikon putih; verifikasi tampilan popup portrait dan landscape tidak overflow (emit/render check atau uji di emulator).
- [x] 2.2 Implementasikan aksi `_checkout`: guard `_checkingOut`, panggil `HomeService().checkout(widget.scan.nomorvisit.toString())`, nonaktifkan tombol dan tampilkan `CircularProgressIndicator` selama request, set `_checkoutError` dan tampilkan pesan error merah di popup jika gagal/status bukan `success out`, serta `Navigator.pop` lalu push `SuccessPage(isCheckIn: false, scan: widget.scan)` saat `success out`; verifikasi manual di emulator untuk jalur sukses dan gagal.
- [x] 2.3 Pastikan `_openCapture` hanya dipakai tombol Check In dan check-in masih membuka `FaceCapturePage` lalu `/checkin`; verifikasi dengan membaca ulang alur dan uji manual singkat di emulator.

## 3. Pembersihan kode & spec

- [x] 3.1 Hapus `lib/app/checkout/checkout_page.dart`, export check-out di `lib/app/app.dart`, route `/checkout` di `lib/config/route.dart`, serta `FaceCaptureMode.checkOut` dan cabangnya di `lib/app/capture/face_capture_page.dart`; verifikasi `grep -rn "CheckOutPage\|/checkout\|FaceCaptureMode.checkOut" lib/` tidak menemukan sisa dan `fvm flutter analyze` bersih.
- [x] 3.2 Perbarui kalimat Purpose di `openspec/specs/face-capture/spec.md` agar menyebut face capture untuk check-in (tidak lagi check-out); verifikasi `openspec validate "remove-checkout-photo-capture" --strict` lulus.

## 4. Verifikasi integrasi

- [x] 4.1 Jalankan `fvm dart format lib`, `fvm flutter analyze`, dan `fvm flutter test`; pastikan ketiganya lulus.
- [x] 4.2 Uji manual di emulator (portrait dan landscape): popup tamu status `in` menampilkan tombol Check Out merah; tap langsung memanggil API tanpa kamera; respons `success out` membuka `SuccessPage` lalu Home; respons gagal menampilkan error di popup tanpa menutupnya; alur check-in tetap berjalan seperti sebelumnya.

## Workflow follow-up

- Arsipkan change setelah verifikasi dan review selesai (`openspec archive remove-checkout-photo-capture`), lalu periksa hasil sinkronisasi spec.
- Update versi/changelog aplikasi dilakukan terpisah di luar change ini.
