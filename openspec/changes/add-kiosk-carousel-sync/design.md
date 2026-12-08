# Design

## Context

Lihat `proposal.md` dan `specs/kiosk-carousel/spec.md` untuk perilaku yang diharapkan.

Kondisi saat ini:

- Home carousel memakai `_slides` statis dan `Image.asset` dari `assets/img/slide-*.png`.
- Belum ada database lokal, cache media, atau pemutar video.
- `AuthService.getAccessToken()` sudah tersedia untuk Bearer token.
- `path_provider` dan `http` sudah menjadi dependency.

## Goals / Non-Goals

**Goals:**

- Carousel lokal-first: Home selalu membaca data dari SQLite.
- Sinkronisasi API saat startup, resume, dan tiap 1 jam selama app aktif.
- Media image/video diunduh ke storage aplikasi dan dipakai dari file lokal.
- Snapshot reconciliation yang aman saat offline atau gagal unduh.
- Video autoplay muted loop hanya pada slide aktif.

**Non-Goals:**

- Sinkronisasi background saat aplikasi tertutup.
- Upload/analytics interaksi carousel.
- Cache media di luar storage aplikasi.
- Perubahan kontrak backend selain endpoint yang sudah ditentukan.

## Decisions

### SQLite dengan `sqflite`

Database kecil dan relasional, jadi `sqflite` cukup. Schema versi 1:

```sql
CREATE TABLE carousel_items (
  remote_id   INTEGER PRIMARY KEY,
  title       TEXT NOT NULL,
  subtitle    TEXT,
  media_type  TEXT NOT NULL,
  local_path  TEXT NOT NULL,
  updated_at  TEXT NOT NULL,
  sort_order  INTEGER NOT NULL,
  synced_at   TEXT NOT NULL
);

CREATE TABLE carousel_meta (
  key   TEXT PRIMARY KEY,
  value TEXT
);
```

`remote_id` menjadi kunci upsert. `sort_order` menjaga urutan response API. `updated_at` disimpan sebagai string mentah karena contoh API tidak menyertakan zona waktu.

### Media disimpan di app support

File disimpan di `getApplicationSupportDirectory()/carousel/`. Nama file:

```text
{id}_{hash(updated_at)}.{ext}
```

Signed S3 URL hanya dipakai saat mengunduh. Yang disimpan di database adalah `local_path`. File ditulis ke `.tmp` lalu di-rename setelah selesai, sehingga file setengah jadi tidak pernah dipakai.

### Snapshot reconciliation

Response API adalah snapshot:

1. Fetch daftar.
2. Untuk setiap item: bandingkan `updated_at` dan keberadaan file.
3. Item baru/berubah/tanpa file → unduh ke temp, rename, lalu upsert.
4. Item tidak berubah → pertahankan.
5. Item lokal yang tidak ada di response → hapus metadata dan file.
6. Jika fetch gagal → tidak ada perubahan sama sekali.
7. Jika unduhan item gagal → item lama dipertahankan; item baru dilewati.

Setiap item di-upsert ke DB segera setelah file media siap, lalu provider di-invalidate agar Home langsung diperbarui tanpa menunggu seluruh download selesai. Item yang hilang dihapus setelah loop; pembersihan orphan dilakukan setelahnya.

### Sinkronisasi hanya saat app aktif

`CarouselSyncService` dipanggil pada startup, `AppLifecycleState.resumed`, dan `Timer.periodic` 1 jam. `last_sync_at` disimpan di `carousel_meta` agar resume tidak selalu memicu fetch. Flag `_isSyncing` mencegah sync ganda. Tidak memakai WorkManager.

### Auth dan error

Gunakan `AuthService.getAccessToken()`. Jika response `401`, refresh token dan ulangi sekali. Error fetch/unduh dicatat lewat `errorCatcher`, tetapi tidak mengosongkan cache.

### Provider dan UI

Repository mengekspos stream/list item lokal. Riverpod menyediakan `carouselItemsProvider`; Home memakai `AsyncValue`:

- data kosong → slide fallback `assets/img/slide-1.png` dengan judul/subtitle bawaan;
- data ada → `PageView` dinamis;
- error → tetap menampilkan data lokal bila ada.

Image memakai `Image.file`. Video memakai `VideoPlayerController.file`; hanya controller slide aktif yang dibuat/diputar (`setLooping(true)`, `setVolume(0)`), lalu di-dispose saat pindah slide atau app background. Timer carousel ±10 detik; video di-pause saat slide berubah.

### Batas dan pembersihan

Media >100 MB ditolak. Setelah sync, file di folder `carousel/` yang tidak direferensikan DB dihapus. Jika file lokal hilang, item dianggap perlu diunduh ulang.

## Risks / Trade-offs

- **Signed URL kedaluwarsa** → unduh segera saat sync, jangan menyimpan URL sebagai sumber tampilan.
- **Video besar/lama** → batas 100 MB, hanya satu controller aktif, pause saat background.
- **App mati saat download** → file `.tmp` diabaikan dan dibersihkan saat sync berikutnya.
- **Fetch sukses tetapi semua unduhan gagal** → snapshot tidak boleh mengosongkan tampilan; item lama dipertahankan.
- **`updated_at` tanpa timezone** → bandingkan string apa adanya; jangan konversi timezone.
- **Sync bersamaan** → flag mutex dan cek `last_sync_at`.
- **Video player menambah ukuran APK** → rilis memakai `--split-per-abi`; update checker memilih APK sesuai ABI perangkat.

## Migration Plan

1. Tambah dependency dan schema DB.
2. Implementasikan model, repository, dan parser.
3. Implementasikan API service, downloader, dan sync service.
4. Tambah provider dan lifecycle timer.
5. Ganti carousel statis di Home dengan data lokal + video.
6. Rollback: Home dapat kembali memakai aset statis; DB/cache dapat dibiarkan tanpa dipakai.

## Open Questions

- Tidak ada; jadwal sync, batas media, dan perilaku video sudah ditetapkan.
