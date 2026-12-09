# Guestbook VMS AREA31

Aplikasi kiosk Android untuk visitor management di AREA31. Tamu memindai QR kunjungan untuk check-in, melakukan verifikasi wajah, lalu menyelesaikan check-out. Layar idle menampilkan carousel informasi yang diperbarui dari API.

## Tangkapan Layar

| Home | Konfirmasi Check In | Konfirmasi Check Out | Pengaturan |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="200" alt="Home kiosk"> | <img src="docs/screenshots/checkin.png" width="200" alt="Konfirmasi check in"> | <img src="docs/screenshots/checkout.png" width="200" alt="Konfirmasi check out"> | <img src="docs/screenshots/pengaturan.png" width="200" alt="Halaman pengaturan"> |

## Fitur

### Alur tamu

- **Check-in dan check-out** dengan memindai QR kunjungan.
- **Verifikasi wajah** memakai ML Kit: overlay kotak wajah dan peringatan saat wajah menoleh, terpotong, atau terlalu jauh.
- **Konfirmasi sebelum aksi** dan layar sukses setelah check-in/check-out.
- **Layar idle** dengan panduan tiga langkah: Pindai QR, Konfirmasi, Selesai.
- **Login kiosk** memakai kredensial dari konfigurasi, dengan token disimpan aman di perangkat.

### Carousel informasi

- Data diambil dari `GET /api/kiosk/carousel` dan disimpan di SQLite, sehingga tetap tampil saat offline.
- Sinkronisasi saat aplikasi dibuka, saat kembali ke foreground, dan setiap 1 jam selama aplikasi aktif.
- Mendukung gambar dan video (autoplay, muted, loop, hanya slide aktif).
- Media diunduh ke penyimpanan lokal dengan batas 100 MB; cache yang tidak terpakai dibersihkan otomatis.
- Fallback ke `assets/img/slide-1.png` jika cache masih kosong atau sinkronisasi gagal.
- Home langsung diperbarui setiap kali satu media selesai diunduh, tanpa menunggu seluruh sinkronisasi.

### Pengaturan dan pemeliharaan

- Toggle overlay wajah dan peringatan visibilitas wajah.
- Pilihan kamera untuk face capture dan pemindai QR, tersimpan terpisah.
- Pemeriksa pembaruan dari GitHub Releases, memilih APK sesuai ABI perangkat.
- Pelaporan error ke Discord.
- Log sinkronisasi dan unduhan media untuk memudahkan diagnosis.

## Teknologi

- Flutter 3.32.8 (dikelola dengan [FVM](https://fvm.app/))
- Riverpod untuk state management
- `sqflite` untuk cache carousel
- `camera` + `google_mlkit_face_detection` untuk verifikasi wajah
- `qr_code_scanner` untuk pemindaian QR
- `video_player` untuk media carousel
- `http`, `logger`, `flutter_secure_storage`, `shared_preferences`

Spesifikasi Android: `minSdk 23`, `targetSdk 35`, application ID `id.area31.kioskmobile`.

## Menjalankan Proyek

Prasyarat: Flutter 3.32.8, Android SDK, dan JDK 17.

```bash
fvm install
fvm flutter pub get
cp .env.example .env
fvm flutter run
```

Isi `.env` sebelum menjalankan aplikasi:

| Key | Keterangan |
|---|---|
| `API` | Base URL API, tanpa garis miring di akhir |
| `USERNAME` | Username login kiosk |
| `PASSWORD` | Password login kiosk |
| `DISCORD_WEBHOOK` | URL webhook untuk pelaporan error (opsional) |

## Build APK

Rilis memakai APK per ABI agar ukurannya kecil:

```bash
fvm flutter build apk --release --split-per-abi \
  --target-platform android-arm,android-arm64
```

Hasil build:

| Perangkat | File | Ukuran |
|---|---|---:|
| ARM 64-bit (umum) | `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` | ±33,5 MB |
| ARM 32-bit | `build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk` | ±27,7 MB |

Gunakan APK `arm64-v8a` untuk kiosk modern. APK universal (`app-release.apk`) membawa native library untuk semua ABI sehingga jauh lebih besar.

## Rilis Otomatis

Workflow `.github/workflows/release.yml` berjalan saat tag `v*` di-push, memverifikasi tag sama dengan versi di `pubspec.yaml`, membangun APK split-per-ABI, lalu mempublikasikan GitHub Release.

```bash
# Versi di pubspec.yaml: 1.3.0+2
git tag -a "v1.3.0+2" -m "Release 1.3.0+2"
git push origin "v1.3.0+2"
```

Secret repository yang dibutuhkan:

| Secret | Keterangan |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | File keystore release dalam base64 |
| `ANDROID_STORE_PASSWORD` | Password keystore |
| `ANDROID_KEY_PASSWORD` | Password key |
| `ANDROID_KEY_ALIAS` | Alias key |
| `API_BASE_URL` | Nilai `API` untuk `.env` saat build |
| `API_USERNAME` | Nilai `USERNAME` |
| `API_PASSWORD` | Nilai `PASSWORD` |
| `DISCORD_WEBHOOK` | Nilai `DISCORD_WEBHOOK` |

Aplikasi memeriksa rilis terbaru dari repositori GitHub dan mengunduh asset APK yang cocok dengan ABI perangkat.

## Struktur Proyek

```text
lib/
├── app/
│   ├── auth/        Login, token, dan sesi kiosk
│   ├── capture/     Kamera, overlay, dan deteksi wajah
│   ├── carousel/    API, cache SQLite, unduhan media, video
│   ├── checkin/     Konfirmasi check-in
│   ├── checkout/    Konfirmasi check-out
│   ├── common/      Halaman dan widget bersama
│   ├── home/        Layar idle dan alur utama
│   ├── init/        Splash dan pengecekan sesi
│   ├── scan/        Pemindai QR
│   └── settings/    Preferensi dan pemeriksa pembaruan
├── config/          Route, versi aplikasi, konfigurasi
└── utils/           Pelaporan error dan helper
```

## Pengujian

```bash
fvm flutter analyze
fvm flutter test
```

Riwayat perubahan ada di [CHANGELOG.md](CHANGELOG.md).
