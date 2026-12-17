# Design

## Context

- Popup hasil pindai (`PopupScan` di `lib/app/scan/scan_widget.dart`) ditampilkan lewat `showDialog` dari `HomePage` setelah QR dipindai. Untuk tamu berstatus `in`, popup menampilkan tombol **Check In** (gold) dan **Check Out**.
- Saat ini tombol Check Out memanggil `_openCapture(FaceCaptureMode.checkOut, '/checkout')`: membuka `FaceCapturePage`, mengisi provider `photo` + `homeScaned`, lalu ke halaman `CheckOutPage`. Tombol konfirmasi di `CheckOutPage` memanggil `HomeService().checkout(nomorvisit, photo)` yang mengirim `photo_data` base64.
- `HomeService.checkout` dan `checkin` berbagi endpoint `PUT /visitor/api/{nomorvisit}/status`; `checkout` mengirim `status: "out"`, `checkout_at`, dan `photo_data`.
- `photo`/`homeScaned` adalah provider global; `photo` tetap dibutuhkan untuk alur check-in.

## Goals / Non-Goals

**Goals:**
- Check-out satu langkah dari popup: tap tombol merah → API → halaman sukses → Home.
- Payload check-out hanya `status: "out"` + `checkout_at`, tanpa `photo_data`.
- Menjaga umpan balik loading dan error di popup tanpa menutup popup.
- Menghapus kode check-out yang tidak terpakai (`CheckOutPage`, route `/checkout`, `FaceCaptureMode.checkOut`, alur capture check-out).

**Non-Goals:**
- Mengubah alur check-in, face capture check-in, atau provider `photo` untuk check-in.
- Mengubah backend/endpoint atau menambah field API baru.
- Mengubah halaman `SuccessPage` atau perilakunya.
- Update versi/changelog aplikasi.

## Decisions

### 1. Check-out langsung dari `PopupScan`
- **Keputusan:** Tombol Check Out di popup memanggil `HomeService().checkout(...)` langsung, tanpa `FaceCapturePage` dan tanpa `CheckOutPage`.
- **Alasan:** Backend menerima `status: "out"` tanpa foto; halaman/pengambilan foto hanya menambah waktu dan berisiko menimpa foto check-in.
- **Alternatif:** (a) mempertahankan `CheckOutPage` tanpa foto — ditolak karena user menginginkan alur popup → sukses → Home; (b) tetap memakai capture — ditolak.

### 2. Payload tanpa `photo_data`
- **Keputusan:** `HomeService.checkout(String nomorvisit)` hanya mengirim:
  ```json
  { "status": "out", "checkout_at": "yyyy-MM-dd HH:mm:ss" }
  ```
  Parameter `File` dan pembacaan/base64 foto dihapus dari `checkout`.
- **Alasan:** Kontrak backend yang dikonfirmasi (opsi A); `checkin` tetap mengirim `photo_data`.
- **Alternatif:** mengirim `photo_data: ""` — tidak perlu dan berisiko ditolak validasi.

### 3. Navigasi setelah sukses
- **Keputusan:** Di `PopupScan`, setelah `result['status'] == 'success out'`, tutup dialog popup (`Navigator.pop`) lalu push `MaterialPageRoute` ke `SuccessPage(isCheckIn: false, scan: widget.scan)`.
- **Alasan:** `PopupScan` berada di atas route dialog; `SuccessPage._goHome` sudah memakai `pushNamedAndRemoveUntil('/', ...)` sehingga Home tetap menjadi tujuan akhir. Pola ini sama dengan perpindahan `CheckOutPage` lama ke `SuccessPage`.
- **Alternatif:** `pushReplacement` langsung dari konteks popup hanya mengganti route dialog sehingga menyisakan Home di bawah tumpukan secara tidak terduga.

### 4. State loading & error di popup
- **Keputusan:** Tambahkan state di `_PopupScanState`: `_checkingOut` dan `_checkoutError`. Selama `_checkingOut`, tombol Check Out menampilkan `CircularProgressIndicator` dan nonaktif, tombol Kembali juga dinonaktifkan. Jika `success out` tidak terpenuhi atau terjadi exception, set `_checkoutError` dan tampilkan pesan error merah di popup; popup tetap terbuka dan tamu tetap `in`.
- **Alasan:** Mencegah double request, menjaga konteks popup, dan memberi umpan balik tanpa dialog tambahan. Guard `_checkingOut` juga melindungi dari tap berulang.
- **Alternatif:** `AlertDialog` error seperti `CheckOutPage` lama — menambah lapisan dialog di kiosk; inline lebih ringkas.

### 5. Tombol Check Out merah
- **Keputusan:** Tombol Check Out di popup memakai background `#DC2626` dan foreground putih (kontras ≥ 4.5:1), termasuk state loading. Tombol Check In tetap gold.
- **Alasan:** Menandai aksi pengakhiran kunjungan sebagai destruktif dan sesuai permintaan user.
- **Alternatif:** `#EF4444` (dipakai untuk ikon error di file yang sama) — kontras teks putih lebih rendah.

### 6. Pembersihan kode check-out
- **Keputusan:** Hapus `lib/app/checkout/checkout_page.dart` beserta export di `lib/app/app.dart` dan route `/checkout` di `lib/config/route.dart`; hapus nilai `checkOut` dari `FaceCaptureMode` dan cabang judulnya di `face_capture_page.dart`; sederhanakan `_openCapture` di `scan_widget.dart` agar hanya untuk check-in.
- **Alasan:** Kode tersebut tidak lagi punya pemanggil dan dapat membingungkan.
- **Catatan:** `photo` dan `homeScaned` tetap dipertahankan untuk check-in; check-out tidak membaca/menulis `photo`.

### 7. Sinkronisasi spec
- **Keputusan:** Delta spec hanya untuk capability `visitor-check-out` (requirement `Ketersediaan check-out`, `Pengiriman check-out`, `Hasil check-out` di-MODIFY; `Pengambilan foto check-out` di-REMOVE). Requirement `face-capture` tetap valid karena capture masih dipakai untuk check-in; kalimat Purpose `face-capture` yang masih menyebut check-out perlu diperbarui terpisah saat implementasi/arsip.

## Risks / Trade-offs

- [Backend menolak payload tanpa `photo_data`] → Sudah dikonfirmasi opsi A (backend menerima update status saja); jika ternyata gagal, error tampil di popup dan status tamu tetap `in`.
- [Double tap / request ganda] → Guard `_checkingOut` + tombol nonaktif selama request.
- [Dialog ditutup saat request berjalan] → Kembali dinonaktifkan saat loading; cek `mounted` sebelum `Navigator`/`setState`.
- [Foto check-in tetap tersimpan di `photo` provider] → Check-out tidak lagi membaca `photo`, jadi tidak ada foto basi yang tampil.
- [Route `/checkout` dihapus] → Tidak ada pemanggil lain di aplikasi; pastikan grep ulang sebelum menghapus.

## Migration Plan

- Langsung ganti kode (tidak ada migrasi data/backend): ubah `home_service.dart`, `scan_widget.dart`, hapus `checkout_page.dart` + export + route + `FaceCaptureMode.checkOut`, perbarui `face_capture_page.dart`.
- Rollback: pulihkan file-file tersebut dari git (alur capture + `CheckOutPage` lama) bila diperlukan.
- Update spec delta diterapkan saat arsip (`openspec archive`).

## Open Questions

- Tidak ada yang memblokir implementasi.
