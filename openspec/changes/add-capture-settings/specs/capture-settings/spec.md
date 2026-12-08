# Spec Delta

## Purpose

Menyediakan preferensi persisten untuk menampilkan atau menyembunyikan overlay wajah dan indikator visibilitas pada alur face capture.

## ADDED Requirements

### Requirement: Menu Pengaturan di Home

Aplikasi SHALL menampilkan item `Pengaturan` pada menu Home, tepat di atas item `Logout`.

#### Scenario: Menu Home dibuka

- **WHEN** staf membuka menu Home
- **THEN** aplikasi menampilkan item `Pengaturan` di atas `Logout`

#### Scenario: Pengaturan dipilih

- **WHEN** staf memilih `Pengaturan`
- **THEN** aplikasi membuka modal pengaturan

### Requirement: Modal pengaturan face capture

Modal SHALL menampilkan dua switch: overlay wajah dan visibilitas wajah. Keduanya SHALL aktif secara default ketika belum ada preferensi tersimpan.

#### Scenario: Belum ada preferensi

- **WHEN** modal dibuka dan belum ada preferensi tersimpan
- **THEN** kedua switch aktif

#### Scenario: Mengubah switch

- **WHEN** staf mengubah salah satu switch
- **THEN** nilai preferensi berubah dan modal tetap terbuka

### Requirement: Persistensi preferensi

Aplikasi SHALL menyimpan perubahan kedua preferensi secara lokal dan SHALL memuatnya kembali saat aplikasi dibuka.

#### Scenario: Setting bertahan setelah restart

- **WHEN** staf menonaktifkan overlay lalu menutup dan membuka kembali aplikasi
- **THEN** overlay tetap nonaktif

#### Scenario: Preferensi belum pernah disimpan

- **WHEN** aplikasi dibuka dan belum ada preferensi
- **THEN** overlay dan visibilitas aktif

### Requirement: Kegagalan penyimpanan preferensi

Jika penyimpanan atau pembacaan preferensi gagal, aplikasi SHALL tetap berjalan dan SHALL menggunakan nilai default aktif.

#### Scenario: Gagal membaca preferensi

- **WHEN** preferensi tidak dapat dibaca
- **THEN** aplikasi memakai default aktif tanpa crash

#### Scenario: Gagal menyimpan preferensi

- **WHEN** preferensi tidak dapat disimpan
- **THEN** perubahan tetap berlaku pada sesi berjalan dan aplikasi tidak crash

### Requirement: Penerapan preferensi pada face capture

Aplikasi SHALL menerapkan preferensi saat halaman face capture dibuka. Overlay nonaktif SHALL menyembunyikan kotak wajah; visibilitas nonaktif SHALL menyembunyikan indikator dan menghentikan evaluasi visibilitas.

#### Scenario: Overlay nonaktif

- **WHEN** staf membuka face capture dengan overlay nonaktif
- **THEN** kotak wajah tidak ditampilkan

#### Scenario: Visibilitas nonaktif

- **WHEN** staf membuka face capture dengan visibilitas nonaktif
- **THEN** indikator visibilitas tidak ditampilkan dan evaluasi visibilitas tidak dijalankan

#### Scenario: Keduanya aktif

- **WHEN** kedua preferensi aktif
- **THEN** overlay dan indikator visibilitas ditampilkan sesuai hasil deteksi
