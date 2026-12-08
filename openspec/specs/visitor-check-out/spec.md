# visitor-check-out Specification

## Purpose

Mencatat keberangkatan tamu dan memperbarui status kunjungan sehingga QR tamu tidak dapat dipakai lagi untuk check-in atau check-out.

## Requirements

### Requirement: Ketersediaan check-out

Aplikasi SHALL menawarkan check-out hanya untuk tamu yang statusnya saat ini in, langsung dari hasil pemindaian tamu.

#### Scenario: Tamu sedang berada di lokasi

- **WHEN** data tamu hasil pindai memiliki status in
- **THEN** aplikasi menampilkan tombol Check Out

#### Scenario: Status tamu bukan in

- **WHEN** data tamu hasil pindai memiliki status selain in
- **THEN** aplikasi tidak menampilkan tombol Check Out

### Requirement: Pengiriman check-out

Saat staf mengonfirmasi check-out, aplikasi SHALL mengirim status tamu out, foto yang dikodekan sebagai base64 melalui field `photo_data`, dan waktu check-out dalam waktu lokal perangkat dengan format `yyyy-MM-dd HH:mm:ss`.

#### Scenario: Konfirmasi check-out

- **WHEN** staf menekan tombol konfirmasi check-out setelah foto diambil
- **THEN** aplikasi mengirim status out, data foto base64, dan waktu check-out ke endpoint status tamu

### Requirement: Hasil check-out

Aplikasi SHALL menampilkan konfirmasi berhasil ketika backend membalas dengan status `success out`, dan SHALL menampilkan pesan error untuk respons lain atau kegagalan jaringan. Setelah check-out berhasil, tamu SHALL tidak lagi ditawari aksi check-in maupun check-out pada pemindaian berikutnya.

#### Scenario: Check-out berhasil

- **WHEN** backend membalas dengan status `success out`
- **THEN** aplikasi menampilkan dialog berhasil dan tamu tidak lagi memiliki aksi pada pemindaian berikutnya

#### Scenario: Check-out gagal

- **WHEN** backend membalas dengan status selain `success out` atau permintaan gagal
- **THEN** aplikasi menampilkan dialog error dan status tamu tetap in

### Requirement: Pengambilan foto check-out

Setelah staf memilih check-out, aplikasi SHALL membuka alur face capture dengan kamera depan. Aplikasi SHALL NOT mengirim permintaan check-out jika pengambilan foto dibatalkan atau tidak menghasilkan foto.

#### Scenario: Staf memilih check-out

- **WHEN** staf menekan tombol Check Out pada tamu berstatus in
- **THEN** aplikasi membuka halaman face capture dengan preview kamera depan

#### Scenario: Pengambilan foto dibatalkan

- **WHEN** staf membatalkan halaman face capture saat check-out
- **THEN** tidak ada permintaan check-out yang dikirim dan status tamu tetap in
