# face-capture Specification

## Purpose

Menyediakan kamera in-app dengan deteksi wajah real-time agar staf dapat memastikan wajah tamu terlihat sebelum mengambil foto check-in atau check-out.

## Requirements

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

### Requirement: Evaluasi visibilitas wajah

Setiap kali wajah utama terdeteksi, aplikasi SHALL mengevaluasi visibilitasnya berdasarkan cropping, jarak, yaw, pitch, dan roll. Evaluasi SHALL dihitung dari wajah utama yang sedang aktif.

#### Scenario: Wajah utama terdeteksi

- **WHEN** kamera mendeteksi wajah utama yang valid
- **THEN** aplikasi mengevaluasi cropping, jarak, dan sudut wajah tersebut

#### Scenario: Tidak ada wajah utama

- **WHEN** tidak ada wajah valid yang terdeteksi
- **THEN** aplikasi tidak menampilkan hasil evaluasi visibilitas

### Requirement: Kriteria wajah terlihat sebagian

Aplikasi SHALL menandai wajah sebagai terlihat sebagian jika minimal satu kondisi terpenuhi: bounding box melewati margin aman frame, lebar wajah kurang dari 20% lebar frame, nilai absolut yaw lebih dari 25 derajat, pitch lebih dari 20 derajat, atau roll lebih dari 20 derajat.

#### Scenario: Wajah terpotong frame

- **WHEN** bounding box wajah utama melewati margin aman frame
- **THEN** aplikasi menandai wajah sebagai terlihat sebagian karena terpotong

#### Scenario: Wajah terlalu jauh

- **WHEN** lebar wajah utama kurang dari 20% lebar frame
- **THEN** aplikasi menandai wajah sebagai terlihat sebagian karena terlalu jauh

#### Scenario: Wajah menoleh

- **WHEN** nilai absolut yaw wajah utama lebih dari 25 derajat
- **THEN** aplikasi menandai wajah sebagai terlihat sebagian karena menoleh

#### Scenario: Wajah mendongak atau menunduk

- **WHEN** nilai absolut pitch wajah utama lebih dari 20 derajat
- **THEN** aplikasi menandai wajah sebagai terlihat sebagian karena arah pandang vertikal

#### Scenario: Kepala miring

- **WHEN** nilai absolut roll wajah utama lebih dari 20 derajat
- **THEN** aplikasi menandai wajah sebagai terlihat sebagian karena kepala miring

### Requirement: Indikator visibilitas wajah

Aplikasi SHALL menampilkan indikator `Wajah terlihat penuh` ketika wajah utama valid dan tidak ada kondisi sebagian, serta indikator `Wajah terlihat sebagian` beserta minimal satu alasan ketika ada kondisi sebagian. Indikator SHALL NOT ditampilkan ketika tidak ada wajah valid.

#### Scenario: Wajah terlihat penuh

- **WHEN** wajah utama valid dan tidak ada kondisi sebagian
- **THEN** indikator menampilkan `Wajah terlihat penuh`

#### Scenario: Wajah terlihat sebagian

- **WHEN** wajah utama valid dan minimal satu kondisi sebagian terdeteksi
- **THEN** indikator menampilkan `Wajah terlihat sebagian` beserta alasannya

#### Scenario: Beberapa alasan sekaligus

- **WHEN** lebih dari satu kondisi sebagian terdeteksi
- **THEN** indikator menampilkan alasan yang terdeteksi tanpa menyembunyikan kondisi lainnya

#### Scenario: Tidak ada wajah valid

- **WHEN** tidak ada wajah valid yang terdeteksi
- **THEN** indikator visibilitas tidak ditampilkan

### Requirement: Peringatan tidak memblokir capture

Aplikasi SHALL tetap mengaktifkan kontrol capture selama ada wajah valid, meskipun indikator visibilitas menunjukkan wajah terlihat sebagian.

#### Scenario: Capture saat wajah sebagian

- **WHEN** wajah utama valid tetapi memiliki minimal satu peringatan visibilitas
- **THEN** tombol capture tetap aktif dan staf dapat mengambil foto

#### Scenario: Capture tanpa wajah

- **WHEN** tidak ada wajah valid yang terdeteksi
- **THEN** tombol capture tetap nonaktif

### Requirement: Stabilitas indikator visibilitas

Aplikasi SHALL mempertahankan status visibilitas yang sedang ditampilkan dan SHALL hanya mengubahnya setelah kondisi baru bertahan selama interval singkat sekitar 500 ms.

#### Scenario: Perubahan posisi sesaat

- **WHEN** wajah hanya sesaat menoleh lalu kembali menghadap depan
- **THEN** indikator tetap menampilkan `Wajah terlihat penuh`

#### Scenario: Perubahan posisi menetap

- **WHEN** wajah menoleh dan bertahan lebih dari interval yang ditentukan
- **THEN** indikator berubah menjadi `Wajah terlihat sebagian`

#### Scenario: Kembali menghadap depan

- **WHEN** wajah kembali menghadap depan dan bertahan lebih dari interval yang ditentukan
- **THEN** indikator kembali menampilkan `Wajah terlihat penuh`
