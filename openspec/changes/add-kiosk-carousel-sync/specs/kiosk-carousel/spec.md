# Spec Delta

## Purpose

Menyediakan konten carousel kiosk yang tersinkron dari backend, disimpan secara lokal, dan tetap tampil saat perangkat offline.

## ADDED Requirements

### Requirement: Pengambilan carousel dari API

Aplikasi SHALL mengambil daftar carousel dari `GET /api/kiosk/carousel` menggunakan Bearer access token dan SHALL membaca field `count` serta `results`.

#### Scenario: Pengambilan berhasil

- **WHEN** backend membalas daftar carousel dengan status sukses
- **THEN** aplikasi memproses seluruh item pada `results`

#### Scenario: Access token kedaluwarsa

- **WHEN** backend membalas `401`
- **THEN** aplikasi memperbarui token dan mencoba permintaan sekali lagi

#### Scenario: Pengambilan gagal

- **WHEN** permintaan tetap gagal setelah percobaan ulang
- **THEN** aplikasi mempertahankan data carousel lokal yang sudah ada

### Requirement: Validasi dan urutan item

Setiap item carousel SHALL memiliki `id`, `title`, `media_type`, `media_url`, dan `updated_at`. Item tanpa `id` atau dengan `media_type` yang tidak didukung SHALL dilewati tanpa menghentikan sinkronisasi. Urutan item SHALL mengikuti urutan `results`.

#### Scenario: Item valid

- **WHEN** item memiliki field wajib dan `media_type` image atau video
- **THEN** item tersebut diproses dan disimpan

#### Scenario: Tipe media tidak didukung

- **WHEN** item memiliki `media_type` selain image atau video
- **THEN** item dilewati dan item lain tetap diproses

#### Scenario: Urutan dipertahankan

- **WHEN** backend mengirim beberapa item dengan urutan tertentu
- **THEN** carousel menampilkan item dengan urutan yang sama

### Requirement: Penyimpanan lokal dan tampilan offline

Aplikasi SHALL menyimpan metadata dan media carousel secara lokal. Home SHALL menampilkan carousel dari data lokal tanpa memerlukan jaringan.

#### Scenario: Perangkat offline

- **WHEN** perangkat tidak memiliki koneksi tetapi data lokal tersedia
- **THEN** carousel tetap tampil dari data lokal

#### Scenario: Belum ada data lokal

- **WHEN** aplikasi dibuka pertama kali dan database lokal masih kosong
- **THEN** Home menampilkan slide fallback `assets/img/slide-1.png` dengan judul dan subtitle bawaan

### Requirement: Sinkronisasi berkala

Aplikasi SHALL menyinkronkan carousel saat startup, saat kembali ke foreground, dan setiap 1 jam selama aplikasi aktif. Sinkronisasi SHALL NOT diwajibkan berjalan saat aplikasi tertutup.

#### Scenario: Aplikasi dibuka

- **WHEN** aplikasi selesai melakukan inisialisasi
- **THEN** aplikasi memulai sinkronisasi carousel

#### Scenario: Kembali ke foreground

- **WHEN** aplikasi kembali aktif dari background
- **THEN** aplikasi memeriksa dan menyinkronkan carousel jika diperlukan

#### Scenario: Satu jam berlalu

- **WHEN** aplikasi aktif selama 1 jam sejak sinkronisasi terakhir
- **THEN** aplikasi menjalankan sinkronisasi berikutnya

#### Scenario: Sinkronisasi sedang berjalan

- **WHEN** permintaan sinkronisasi baru muncul saat sinkronisasi lain belum selesai
- **THEN** aplikasi tidak menjalankan sinkronisasi ganda

### Requirement: Rekonsiliasi snapshot

Response API SHALL diperlakukan sebagai snapshot. Item baru atau yang `updated_at`-nya berubah SHALL diunduh dan disimpan; item yang tidak berubah SHALL dipertahankan; item yang tidak ada di response SHALL dihapus dari penyimpanan lokal.

#### Scenario: Item baru

- **WHEN** response berisi item yang belum ada secara lokal
- **THEN** aplikasi mengunduh media dan menyimpan item tersebut

#### Scenario: Item berubah

- **WHEN** `updated_at` sebuah item berbeda dari nilai lokal
- **THEN** aplikasi mengunduh ulang media dan memperbarui item

#### Scenario: Item tidak berubah

- **WHEN** `updated_at` sama dengan nilai lokal dan file media tersedia
- **THEN** aplikasi mempertahankan item tanpa mengunduh ulang

#### Scenario: Item dihapus dari backend

- **WHEN** sebuah item lokal tidak ada lagi di response API
- **THEN** aplikasi menghapus metadata dan file media item tersebut

#### Scenario: Snapshot gagal diambil

- **WHEN** response API tidak berhasil diperoleh
- **THEN** aplikasi tidak menghapus item lokal

### Requirement: Unduhan media

Aplikasi SHALL mengunduh media dari `media_url` ke penyimpanan lokal saat item baru atau berubah. Signed URL SHALL hanya dipakai untuk mengunduh dan SHALL NOT menjadi sumber tampilan jangka panjang.

#### Scenario: Unduhan berhasil

- **WHEN** media berhasil diunduh
- **THEN** aplikasi menyimpan file lokal dan memakai file tersebut untuk tampilan

#### Scenario: Unduhan item baru gagal

- **WHEN** unduhan media untuk item baru gagal
- **THEN** item tersebut dilewati dan item lain tetap diproses

#### Scenario: Unduhan item lama gagal

- **WHEN** unduhan pembaruan gagal untuk item yang sudah ada
- **THEN** aplikasi mempertahankan file dan metadata lama

#### Scenario: File lokal hilang

- **WHEN** metadata ada tetapi file media lokal tidak ditemukan
- **THEN** aplikasi mengunduh ulang media tersebut

### Requirement: Batas ukuran dan pembersihan

Aplikasi SHALL menolak media yang melebihi 100 MB dan SHALL menghapus file lokal yang tidak lagi direferensikan oleh metadata carousel.

#### Scenario: Media terlalu besar

- **WHEN** ukuran media melebihi 100 MB
- **THEN** media tidak disimpan dan item dilewati

#### Scenario: File orphan

- **WHEN** file media lokal tidak lagi memiliki metadata yang merujuknya
- **THEN** file tersebut dihapus

### Requirement: Rendering image dan video

Aplikasi SHALL menampilkan image dari file lokal. Video SHALL diputar otomatis, tanpa suara, dan berulang hanya saat slide video aktif; video pada slide lain SHALL dihentikan.

#### Scenario: Slide image

- **WHEN** slide aktif bertipe image
- **THEN** aplikasi menampilkan image dari file lokal

#### Scenario: Slide video aktif

- **WHEN** slide aktif bertipe video
- **THEN** aplikasi memutar video secara otomatis, muted, dan loop

#### Scenario: Pindah dari slide video

- **WHEN** carousel berpindah dari slide video ke slide lain
- **THEN** video tersebut dihentikan dan controller-nya dilepas

### Requirement: Kondisi kosong dan kegagalan

Jika tidak ada item lokal, Home SHALL menampilkan slide fallback `assets/img/slide-1.png` dengan judul dan subtitle bawaan. Kegagalan sinkronisasi SHALL NOT menghalangi tampilan data lokal yang sudah ada.

#### Scenario: Tidak ada item

- **WHEN** tidak ada item carousel di penyimpanan lokal
- **THEN** Home menampilkan slide fallback `assets/img/slide-1.png`

#### Scenario: Sinkronisasi gagal tanpa cache

- **WHEN** sinkronisasi gagal dan tidak ada item lokal
- **THEN** Home menampilkan slide fallback `assets/img/slide-1.png`

#### Scenario: Sinkronisasi gagal dengan cache

- **WHEN** sinkronisasi gagal tetapi item lokal tersedia
- **THEN** Home tetap menampilkan item lokal tanpa pesan yang menghalangi
