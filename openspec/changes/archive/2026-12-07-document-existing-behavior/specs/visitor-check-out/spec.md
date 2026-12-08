# Spec Delta

## Purpose

Mencatat keberangkatan tamu dan memperbarui status kunjungan sehingga QR tamu tidak dapat dipakai lagi untuk check-in atau check-out.

## ADDED Requirements

### Requirement: Ketersediaan check-out

Aplikasi SHALL menawarkan check-out hanya untuk tamu yang statusnya saat ini in, langsung dari hasil pemindaian tamu.

#### Scenario: Tamu sedang berada di lokasi

- **WHEN** data tamu hasil pindai memiliki status in
- **THEN** aplikasi menampilkan tombol Check Out

#### Scenario: Status tamu bukan in

- **WHEN** data tamu hasil pindai memiliki status selain in
- **THEN** aplikasi tidak menampilkan tombol Check Out

### Requirement: Pengiriman check-out

Saat staf mengonfirmasi check-out, aplikasi SHALL mengirim status tamu out beserta waktu check-out dalam waktu lokal perangkat dengan format `yyyy-MM-dd HH:mm:ss`.

#### Scenario: Konfirmasi check-out

- **WHEN** staf menekan tombol Check Out pada tamu berstatus in
- **THEN** aplikasi mengirim status out dan waktu check-out ke endpoint status tamu

### Requirement: Hasil check-out

Aplikasi SHALL menampilkan konfirmasi berhasil ketika backend membalas dengan status `success out`, dan SHALL menampilkan pesan error untuk respons lain atau kegagalan jaringan. Setelah check-out berhasil, tamu SHALL tidak lagi ditawari aksi check-in maupun check-out pada pemindaian berikutnya.

#### Scenario: Check-out berhasil

- **WHEN** backend membalas dengan status `success out`
- **THEN** aplikasi menampilkan dialog berhasil dan tamu tidak lagi memiliki aksi pada pemindaian berikutnya

#### Scenario: Check-out gagal

- **WHEN** backend membalas dengan status selain `success out` atau permintaan gagal
- **THEN** aplikasi menampilkan dialog error dan status tamu tetap in
