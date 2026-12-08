# authentication Specification

## Purpose

Memastikan hanya staf terautentikasi yang dapat mengakses data tamu, serta menjaga sesi tetap aktif tanpa meminta kredensial berulang.

## Requirements

### Requirement: Login dengan kredensial

Aplikasi SHALL mengautentikasi staf dengan mengirim username dan password ke endpoint token backend. Saat berhasil, aplikasi SHALL menyimpan access token dan refresh token di secure storage perangkat sebelum membuka layar utama.

#### Scenario: Login berhasil

- **WHEN** staf mengirim username dan password yang valid
- **THEN** aplikasi menyimpan access token dan refresh token, lalu membuka layar utama

#### Scenario: Login ditolak

- **WHEN** backend menolak kredensial yang dikirim
- **THEN** aplikasi menampilkan pesan error dari backend atau pesan umum, dan staf tetap berada di layar login

### Requirement: Pemulihan sesi saat aplikasi dibuka

Saat dibuka, aplikasi SHALL mencoba memperoleh sesi valid menggunakan refresh token yang tersimpan. Aplikasi SHALL membuka layar utama hanya jika sesi berhasil diperoleh; jika tidak, aplikasi SHALL membuka layar login.

#### Scenario: Refresh token valid

- **WHEN** aplikasi dibuka dan refresh token yang tersimpan masih diterima backend
- **THEN** aplikasi membuka layar utama

#### Scenario: Tidak ada refresh token

- **WHEN** aplikasi dibuka tanpa refresh token tersimpan
- **THEN** aplikasi membuka layar login

#### Scenario: Refresh token ditolak

- **WHEN** aplikasi dibuka dan backend menolak refresh token yang tersimpan
- **THEN** aplikasi membuka layar login

### Requirement: Masa berlaku access token

Sebelum memanggil endpoint terlindungi, aplikasi SHALL menganggap access token hanya dapat dipakai jika waktu kedaluwarsanya masih di masa depan. Jika token tidak ada atau sudah kedaluwarsa, aplikasi SHALL mencoba refresh terlebih dahulu.

#### Scenario: Access token masih berlaku

- **WHEN** access token tersimpan belum kedaluwarsa
- **THEN** aplikasi memakai token tersebut tanpa melakukan refresh

#### Scenario: Access token kedaluwarsa

- **WHEN** access token tersimpan sudah kedaluwarsa dan refresh token masih diterima
- **THEN** aplikasi memperbarui access token sebelum melanjutkan permintaan

#### Scenario: Refresh gagal

- **WHEN** access token tidak dapat diperbarui
- **THEN** operasi terlindungi tidak berhasil dan aplikasi melaporkan error tanpa menampilkan data tamu

### Requirement: Request terlindungi membawa token

Aplikasi SHALL menyertakan access token sebagai kredensial Bearer pada setiap permintaan data tamu ke backend.

#### Scenario: Permintaan data tamu

- **WHEN** aplikasi meminta detail tamu atau memperbarui status tamu
- **THEN** permintaan tersebut membawa header Authorization dengan access token terbaru

### Requirement: Logout

Aplikasi SHALL menghapus access token dan refresh token yang tersimpan ketika staf mengonfirmasi logout, lalu SHALL menjalankan pemeriksaan sesi sehingga layar login ditampilkan.

#### Scenario: Logout dikonfirmasi

- **WHEN** staf mengonfirmasi logout
- **THEN** aplikasi menghapus kedua token dan menampilkan layar login

#### Scenario: Logout dibatalkan

- **WHEN** staf membatalkan konfirmasi logout
- **THEN** sesi tetap aktif dan layar utama tetap ditampilkan
