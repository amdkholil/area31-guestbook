# visitor-check-in Specification

## Purpose

Mencatat kedatangan tamu beserta foto sebagai bukti check-in dan memperbarui status kunjungan di backend.

## Requirements

### Requirement: Pratinjau sebelum konfirmasi check-in

Setelah staf memilih check-in, aplikasi SHALL membuka alur face capture dengan kamera depan dan overlay deteksi wajah, lalu SHALL menampilkan foto hasil capture bersama nomor kunjungan, tipe tamu, nama, perusahaan, dan tujuan kunjungan sebelum staf mengonfirmasi.

#### Scenario: Staf memilih check-in

- **WHEN** staf menekan tombol Check In pada data tamu yang berstatus waiting
- **THEN** aplikasi membuka halaman face capture dengan preview kamera depan

#### Scenario: Foto berhasil diambil

- **WHEN** staf mengambil foto pada halaman face capture
- **THEN** aplikasi menampilkan halaman konfirmasi berisi foto dan data tamu

### Requirement: Foto wajib untuk check-in

Aplikasi SHALL NOT mengirim permintaan check-in jika pengambilan foto dibatalkan atau tidak menghasilkan foto.

#### Scenario: Pengambilan foto dibatalkan

- **WHEN** staf membatalkan pengambilan foto
- **THEN** tidak ada permintaan check-in yang dikirim dan status tamu tidak berubah

### Requirement: Pengiriman check-in

Saat staf mengonfirmasi, aplikasi SHALL mengirim status tamu in beserta foto yang dikodekan sebagai base64 dan waktu check-in dalam waktu lokal perangkat dengan format `yyyy-MM-dd HH:mm:ss`.

#### Scenario: Konfirmasi check-in

- **WHEN** staf menekan tombol konfirmasi check-in
- **THEN** aplikasi mengirim status in, data foto base64, dan waktu check-in ke endpoint status tamu

### Requirement: Hasil check-in

Aplikasi SHALL menampilkan konfirmasi berhasil dan kembali ke layar utama ketika backend membalas dengan status `success in`. Untuk respons lain atau kegagalan jaringan, aplikasi SHALL menampilkan pesan error dan kembali ke layar utama.

#### Scenario: Check-in berhasil

- **WHEN** backend membalas dengan status `success in`
- **THEN** aplikasi menampilkan dialog berhasil dan kembali ke layar utama

#### Scenario: Check-in gagal

- **WHEN** backend membalas dengan status selain `success in` atau permintaan gagal
- **THEN** aplikasi menampilkan dialog error dan kembali ke layar utama
