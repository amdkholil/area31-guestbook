# Spec Delta

## ADDED Requirements

### Requirement: Pengambilan foto check-out

Setelah staf memilih check-out, aplikasi SHALL membuka alur face capture dengan kamera depan. Aplikasi SHALL NOT mengirim permintaan check-out jika pengambilan foto dibatalkan atau tidak menghasilkan foto.

#### Scenario: Staf memilih check-out

- **WHEN** staf menekan tombol Check Out pada tamu berstatus in
- **THEN** aplikasi membuka halaman face capture dengan preview kamera depan

#### Scenario: Pengambilan foto dibatalkan

- **WHEN** staf membatalkan halaman face capture saat check-out
- **THEN** tidak ada permintaan check-out yang dikirim dan status tamu tetap in

## MODIFIED Requirements

### Requirement: Pengiriman check-out

Saat staf mengonfirmasi check-out, aplikasi SHALL mengirim status tamu out, foto yang dikodekan sebagai base64 melalui field `photo_data`, dan waktu check-out dalam waktu lokal perangkat dengan format `yyyy-MM-dd HH:mm:ss`.

#### Scenario: Konfirmasi check-out

- **WHEN** staf menekan tombol konfirmasi check-out setelah foto diambil
- **THEN** aplikasi mengirim status out, data foto base64, dan waktu check-out ke endpoint status tamu
