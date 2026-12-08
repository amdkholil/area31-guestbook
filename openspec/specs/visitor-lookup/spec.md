# visitor-lookup Specification

## Purpose

Memungkinkan staf memindai QR tamu dan menentukan apakah tamu boleh check-in, harus check-out, atau tidak dapat dilayani berdasarkan data dari backend.

## Requirements

### Requirement: Pemindaian QR

Aplikasi SHALL membuka pemindai QR berbasis kamera dan hanya memproses kode pertama yang berhasil dibaca per sesi pemindaian. Staf SHALL dapat mengganti kamera depan atau belakang, dan pilihan kamera SHALL dipakai lagi pada pemindaian berikutnya dalam sesi aplikasi yang sama.

#### Scenario: QR berhasil dipindai

- **WHEN** kamera berhasil membaca sebuah kode QR
- **THEN** dialog pemindai ditutup dan kode tersebut dipakai untuk mencari data tamu

#### Scenario: Beberapa kode terbaca

- **WHEN** kamera membaca lebih dari satu kode selama dialog pemindai terbuka
- **THEN** hanya kode pertama yang diproses

#### Scenario: Ganti kamera

- **WHEN** staf menekan tombol ganti kamera
- **THEN** kamera aktif berganti antara depan dan belakang, dan pilihan tersebut dipakai pada pemindaian berikutnya

### Requirement: Pengambilan detail tamu

Setelah pemindaian berhasil, aplikasi SHALL meminta detail tamu ke backend menggunakan kode hasil pindai dan SHALL menampilkan nomor kunjungan, tipe tamu, nama, perusahaan, dan tujuan kunjungan ketika data ditemukan.

#### Scenario: Data tamu ditemukan

- **WHEN** kode hasil pindai cocok dengan data tamu di backend
- **THEN** aplikasi menampilkan nomor kunjungan, tipe tamu, nama, perusahaan, dan tujuan kunjungan

#### Scenario: Data tamu tidak ditemukan

- **WHEN** backend menyatakan kode hasil pindai tidak terdaftar
- **THEN** aplikasi menampilkan pesan bahwa QR code tidak terdaftar dan tidak menawarkan aksi apa pun

### Requirement: Penentuan aksi berdasarkan status tamu

Aplikasi SHALL menawarkan check-in hanya ketika status tamu adalah waiting, serta menawarkan check-out hanya ketika status tamu adalah in. Untuk status lain, aplikasi SHALL menampilkan data tamu tanpa tombol aksi.

#### Scenario: Tamu menunggu check-in

- **WHEN** status tamu adalah waiting dan data tamu ditemukan
- **THEN** aplikasi menampilkan tombol Check In

#### Scenario: Tamu sudah check-in

- **WHEN** status tamu adalah in
- **THEN** aplikasi menampilkan tombol Check Out

#### Scenario: Tamu sudah check-out

- **WHEN** status tamu adalah out
- **THEN** aplikasi menampilkan keterangan bahwa QR sudah dipakai check-out dan tidak menampilkan tombol aksi

### Requirement: Penolakan QR yang tidak valid

Aplikasi SHALL menolak pemrosesan QR dan tidak menampilkan aksi ketika pencarian data tamu gagal, salah satu validasi tamu tidak bernilai benar, atau token QR tidak valid. Pesan yang ditampilkan SHALL menyebutkan alasan yang diketahui, termasuk QR kedaluwarsa, sudah check-out, memerlukan validasi, tidak terdaftar, atau token tidak valid.

#### Scenario: Validasi tamu belum lengkap

- **WHEN** data tamu ditemukan tetapi salah satu validasi belum bernilai benar
- **THEN** aplikasi menampilkan pesan bahwa QR memerlukan validasi dan tidak menampilkan aksi

#### Scenario: Token QR tidak valid

- **WHEN** backend menyatakan token QR tidak valid atau kedaluwarsa
- **THEN** aplikasi menampilkan pesan bahwa QR tidak valid atau kedaluwarsa dan tidak menampilkan aksi

#### Scenario: QR dengan status kedaluwarsa ditolak

- **WHEN** QR ditolak dan status tamu adalah expired
- **THEN** aplikasi menampilkan pesan bahwa QR sudah kedaluwarsa dan tidak menampilkan aksi
