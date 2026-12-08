# Spec Delta

## MODIFIED Requirements

### Requirement: Pratinjau sebelum konfirmasi check-in

Setelah staf memilih check-in, aplikasi SHALL membuka alur face capture dengan kamera depan dan overlay deteksi wajah, lalu SHALL menampilkan foto hasil capture bersama nomor kunjungan, tipe tamu, nama, perusahaan, dan tujuan kunjungan sebelum staf mengonfirmasi.

#### Scenario: Staf memilih check-in

- **WHEN** staf menekan tombol Check In pada data tamu yang berstatus waiting
- **THEN** aplikasi membuka halaman face capture dengan preview kamera depan

#### Scenario: Foto berhasil diambil

- **WHEN** staf mengambil foto pada halaman face capture
- **THEN** aplikasi menampilkan halaman konfirmasi berisi foto dan data tamu
