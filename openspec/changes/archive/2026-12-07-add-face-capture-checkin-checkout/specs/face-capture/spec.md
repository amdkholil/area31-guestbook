# Spec Delta

## Purpose

Menyediakan kamera in-app dengan deteksi wajah real-time agar staf dapat memastikan wajah tamu terlihat sebelum mengambil foto check-in atau check-out.

## ADDED Requirements

### Requirement: Preview kamera dengan deteksi wajah

Aplikasi SHALL menampilkan preview kamera depan secara langsung dan SHALL mendeteksi wajah pada frame secara on-device. Setiap wajah yang terdeteksi SHALL ditandai dengan kotak pada preview.

#### Scenario: Wajah masuk ke frame

- **WHEN** sebuah wajah terdeteksi pada frame kamera
- **THEN** aplikasi menampilkan kotak yang mengikuti posisi wajah tersebut

#### Scenario: Wajah keluar dari frame

- **WHEN** wajah yang sebelumnya terdeteksi tidak lagi terlihat
- **THEN** kotak untuk wajah tersebut hilang dari preview

### Requirement: Badge status deteksi

Aplikasi SHALL menampilkan badge `Wajah terdeteksi` ketika minimal satu wajah valid terdeteksi dan badge `Wajah tidak terdeteksi` ketika tidak ada wajah valid yang terdeteksi.

#### Scenario: Minimal satu wajah valid terdeteksi

- **WHEN** kamera mendeteksi satu wajah valid atau lebih
- **THEN** badge menampilkan `Wajah terdeteksi`

#### Scenario: Tidak ada wajah valid terdeteksi

- **WHEN** kamera tidak mendeteksi wajah valid
- **THEN** badge menampilkan `Wajah tidak terdeteksi`

### Requirement: Fokus wajah terbesar

Ketika lebih dari satu wajah terdeteksi, aplikasi SHALL memilih wajah dengan area terbesar sebagai wajah utama. Kotak wajah utama SHALL dibedakan dari kotak wajah sekunder, dan semua wajah yang terdeteksi SHALL tetap ditandai.

#### Scenario: Dua wajah terdeteksi

- **WHEN** kamera mendeteksi dua wajah dengan ukuran berbeda
- **THEN** aplikasi menandai wajah yang lebih besar sebagai wajah utama dan wajah lainnya sebagai wajah sekunder

### Requirement: Stabilitas wajah utama

Aplikasi SHALL mempertahankan wajah utama yang sedang aktif dan SHALL hanya menggantinya setelah wajah lain konsisten menjadi yang terbesar selama interval singkat, sehingga penanda tidak berpindah saat wajah saling berdekatan.

#### Scenario: Wajah lain lebih besar sesaat

- **WHEN** wajah lain hanya sesaat terlihat lebih besar
- **THEN** aplikasi tetap mempertahankan wajah utama sebelumnya

#### Scenario: Wajah lain konsisten lebih besar

- **WHEN** wajah lain konsisten menjadi yang terbesar selama interval yang ditentukan
- **THEN** aplikasi mengganti wajah utama ke wajah tersebut

### Requirement: Ukuran minimum wajah

Aplikasi SHALL menganggap wajah yang ukurannya berada di bawah ambang minimum sebagai tidak valid untuk penentuan badge dan status tombol capture.

#### Scenario: Hanya wajah kecil terdeteksi

- **WHEN** satu-satunya wajah yang terdeteksi berada di bawah ambang ukuran minimum
- **THEN** badge menampilkan `Wajah tidak terdeteksi` dan tombol capture nonaktif

#### Scenario: Wajah valid dan wajah kecil terdeteksi

- **WHEN** terdapat minimal satu wajah yang memenuhi ambang ukuran minimum
- **THEN** badge menampilkan `Wajah terdeteksi` dan tombol capture aktif

### Requirement: Kontrol pengambilan foto

Aplikasi SHALL menonaktifkan kontrol capture ketika tidak ada wajah valid yang terdeteksi dan SHALL mengaktifkannya ketika minimal satu wajah valid terdeteksi.

#### Scenario: Tombol capture saat tidak ada wajah

- **WHEN** tidak ada wajah valid yang terdeteksi
- **THEN** tombol capture tidak dapat ditekan

#### Scenario: Tombol capture saat wajah terdeteksi

- **WHEN** minimal satu wajah valid terdeteksi
- **THEN** tombol capture dapat ditekan

### Requirement: Pengambilan dan pembatalan foto

Saat staf mengambil foto, aplikasi SHALL menghasilkan foto dari kamera depan dan meneruskannya ke halaman konfirmasi. Jika staf membatalkan, aplikasi SHALL NOT menghasilkan foto atau mengubah status tamu.

#### Scenario: Foto diambil

- **WHEN** staf menekan tombol capture saat wajah valid terdeteksi
- **THEN** aplikasi menghasilkan foto dan meneruskannya ke halaman konfirmasi

#### Scenario: Pengambilan dibatalkan

- **WHEN** staf membatalkan halaman face capture
- **THEN** tidak ada foto yang dihasilkan dan status tamu tidak berubah

### Requirement: Foto asli tanpa overlay

Aplikasi SHALL menyimpan dan mengirim foto asli tanpa kotak atau badge yang digambar pada preview.

#### Scenario: Foto dikirim ke backend

- **WHEN** foto hasil capture dikirim ke backend
- **THEN** foto tersebut tidak memuat kotak atau badge overlay
