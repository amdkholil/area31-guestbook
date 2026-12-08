# Spec Delta

## ADDED Requirements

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
