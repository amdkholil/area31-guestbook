# Changelog

Semua perubahan penting pada aplikasi ini didokumentasikan di file ini.

Format mengikuti [Keep a Changelog](https://keepachangelog.com/id/1.1.0/).

## [1.3.5+7] - 2026-12-17

### Diubah

- Launcher icon Android & iOS diganti memakai mark Area31 dari SVG terbaru (emas `#bcc150` di background hitam) untuk icon legacy dan adaptive icon.
- Home landscape ditata ulang agar lebih terisi dan proporsional: langkah-langkah (`_buildSteps`) dipindah ke atas tombol scan, kartu carousel memakai rasio 5:4 di bagian atas, teks footer pindah ke bawah kolom kiri, dan tombol **PINDAI QR** menjadi kartu persegi 200×200 yang terpusat.
- Kartu carousel: area title & subtitle dibuat ringkas mengikuti tinggi konten sehingga media tampil lebih tinggi.

## [1.3.4+6] - 2026-12-17

### Diubah

- Check-out kini langsung dari popup hasil pindai: tombol **Check Out** berwarna merah memanggil API tanpa face capture dan tanpa halaman konfirmasi foto.
- Payload check-out hanya mengirim `status` `out` dan `checkout_at` (tanpa `photo_data`); saat berhasil aplikasi membuka halaman sukses Check Out lalu kembali ke Home.
- Selama check-out berjalan tombol menampilkan indikator loading; kegagalan menampilkan pesan error di popup dan status tamu tetap `in`.

### Dihapus

- Halaman konfirmasi check-out (`CheckOutPage`), route `/checkout`, dan mode check-out pada `FaceCapturePage`; face capture tetap dipakai untuk check-in.

## [1.3.3+5] - 2026-12-17

### Ditambahkan

- Dukungan orientasi landscape di seluruh alur (Home, login, inisialisasi, check-in/check-out, kamera, dan sukses) dengan layout responsif.
- Background ambient baru (`AppBackground`) dengan grid/aksen glow yang konsisten di semua halaman.
- Jam live di header Home.

### Diubah

- Orientasi Android mengikuti sensor; Flutter mengizinkan portrait dan landscape.
- Layout Home landscape: kartu QR dan carousel disesuaikan agar proporsional.

### Diperbaiki

- Preview kamera saat check-in/check-out tidak lagi penyok atau miring di landscape: `CameraPreview` dipertahankan agar rotasi `camera_android_camerax` lengkap, tanpa `AspectRatio` tambahan yang mendistorsi gambar.

## [1.3.2+4] - 2026-12-16

### Diperbaiki

- Build release memakai API production (`https://vms.area31.id`); rilis sebelumnya masih menunjuk API development karena secret `API_BASE_URL` belum diperbarui.

## [1.3.1+3] - 2026-12-10

### Diubah

- Icon launcher Android dan iOS memakai logo Area31 (`assets/img/logo_small.png`) dengan background hitam.
- Menambahkan adaptive icon Android (foreground + background `#000000`) dan aset `app_icon` 1024x1024.
- Menambahkan `flutter_launcher_icons` dan konfigurasi `flutter_launcher_icons.yaml`.

## [1.3.0+2] - 2026-12-08

### Ditambahkan

- Carousel dinamis dari `GET /api/kiosk/carousel` dengan cache SQLite dan media lokal.
- Sinkronisasi carousel saat startup, kembali ke foreground, dan setiap 1 jam selama aplikasi aktif.
- Dukungan media gambar dan video (autoplay, muted, loop, hanya slide aktif).
- Fallback `assets/img/slide-1.png` saat cache kosong atau sinkronisasi gagal.
- Halaman Settings: toggle face overlay, toggle face visibility, pilihan kamera face capture dan QR.
- Pemeriksa pembaruan dari GitHub Releases di Settings, termasuk unduhan APK sesuai ABI perangkat dan izin instalasi.
- Pelaporan error ke Discord.
- Log detail untuk sinkronisasi carousel, unduhan media, progres, dan pembersihan cache.
- UI kiosk portrait baru: Home idle, menu, konfirmasi check-in/check-out, layar sukses, panduan kamera, dan tombol retake.
- Release signing dan workflow GitHub Actions untuk build APK split-per-ABI.
- Unit test untuk carousel, pemilihan kamera, face overlay, dan pemilihan asset pembaruan.

### Diubah

- Application ID menjadi `id.area31.kioskmobile`.
- Penyimpanan carousel menjadi incremental per item agar Home langsung diperbarui setelah unduhan selesai.
- Rilis APK memakai `--split-per-abi`: arm64-v8a ±33,5 MB dan armeabi-v7a ±27,7 MB.
- Update checker memilih asset APK berdasarkan ABI perangkat, bukan asset pertama.

### Diperbaiki

- Home tidak lagi menunggu seluruh proses sinkronisasi selesai untuk menampilkan item yang sudah terunduh.
- Signed URL media tidak dicatat lengkap di log, hanya host-nya.
- Item lama tetap dipertahankan jika seluruh unduhan media gagal.

### Dihapus

- Paket yang tidak terpakai: `cupertino_icons`, `image_picker`, `lottie`, dan `flutter_carousel_widget`.
- Slide statis `slide-2.png` dan `slide-3.png`.
- Integrasi Slack, diganti pelaporan ke Discord.
