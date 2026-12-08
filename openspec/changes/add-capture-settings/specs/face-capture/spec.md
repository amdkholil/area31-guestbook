# Spec Delta

## MODIFIED Requirements

### Requirement: Preview kamera dengan deteksi wajah

Aplikasi SHALL menampilkan preview kamera depan secara langsung dan SHALL mendeteksi wajah pada frame secara on-device. Jika overlay diaktifkan, setiap wajah yang terdeteksi SHALL ditandai dengan kotak pada preview.

#### Scenario: Wajah masuk ke frame

- **WHEN** sebuah wajah terdeteksi dan overlay aktif
- **THEN** aplikasi menampilkan kotak yang mengikuti posisi wajah tersebut

#### Scenario: Wajah keluar dari frame

- **WHEN** wajah yang sebelumnya terdeteksi tidak lagi terlihat
- **THEN** kotak untuk wajah tersebut hilang dari preview

#### Scenario: Overlay nonaktif

- **WHEN** overlay nonaktif dan wajah terdeteksi
- **THEN** aplikasi tidak menggambar kotak wajah

### Requirement: Evaluasi visibilitas wajah

Jika visibilitas diaktifkan, setiap kali wajah utama terdeteksi, aplikasi SHALL mengevaluasi visibilitasnya berdasarkan cropping, jarak, yaw, pitch, dan roll. Evaluasi SHALL dihitung dari wajah utama yang sedang aktif. Jika visibilitas dinonaktifkan, aplikasi SHALL NOT mengevaluasi visibilitas.

#### Scenario: Wajah utama terdeteksi

- **WHEN** kamera mendeteksi wajah utama yang valid dan visibilitas aktif
- **THEN** aplikasi mengevaluasi cropping, jarak, dan sudut wajah tersebut

#### Scenario: Visibilitas nonaktif

- **WHEN** visibilitas nonaktif
- **THEN** aplikasi tidak mengevaluasi visibilitas dan tidak menampilkan hasilnya

#### Scenario: Tidak ada wajah utama

- **WHEN** tidak ada wajah valid yang terdeteksi
- **THEN** aplikasi tidak menampilkan hasil evaluasi visibilitas

### Requirement: Indikator visibilitas wajah

Jika visibilitas diaktifkan, aplikasi SHALL menampilkan indikator `Wajah terlihat penuh` ketika wajah utama valid dan tidak ada kondisi sebagian, serta indikator `Wajah terlihat sebagian` beserta minimal satu alasan ketika ada kondisi sebagian. Indikator SHALL NOT ditampilkan ketika tidak ada wajah valid atau ketika visibilitas dinonaktifkan.

#### Scenario: Wajah terlihat penuh

- **WHEN** visibilitas aktif, wajah utama valid, dan tidak ada kondisi sebagian
- **THEN** indikator menampilkan `Wajah terlihat penuh`

#### Scenario: Wajah terlihat sebagian

- **WHEN** visibilitas aktif, wajah utama valid, dan minimal satu kondisi sebagian terdeteksi
- **THEN** indikator menampilkan `Wajah terlihat sebagian` beserta alasannya

#### Scenario: Beberapa alasan sekaligus

- **WHEN** lebih dari satu kondisi sebagian terdeteksi
- **THEN** indikator menampilkan alasan yang terdeteksi tanpa menyembunyikan kondisi lainnya

#### Scenario: Tidak ada wajah valid

- **WHEN** tidak ada wajah valid yang terdeteksi
- **THEN** indikator visibilitas tidak ditampilkan

#### Scenario: Visibilitas nonaktif

- **WHEN** visibilitas nonaktif dan wajah utama valid
- **THEN** indikator visibilitas tidak ditampilkan
