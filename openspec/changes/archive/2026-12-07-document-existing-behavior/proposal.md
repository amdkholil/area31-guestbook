# Proposal

## Why

Aplikasi Guestbook VMS Area31 sudah dipakai untuk operasional penerimaan tamu, tetapi belum memiliki spesifikasi perilaku. Tanpa baseline yang terdokumentasi, perubahan berikutnya berisiko mengubah alur autentikasi, check-in, atau check-out tanpa disadari.

## What Changes

- Menambahkan spesifikasi as-built untuk perilaku yang sudah berjalan; tidak ada perubahan kode atau perilaku runtime.
- Mendokumentasikan kontrak autentikasi, pencarian tamu melalui QR, check-in, check-out, dan pelaporan error.
- Menetapkan baseline untuk perubahan berikutnya: perilaku baru harus dinyatakan sebagai delta terhadap spesifikasi ini.

## Capabilities

### New Capabilities

- `authentication`: login kredensial, pemulihan sesi saat aplikasi dibuka, refresh dan masa berlaku token, serta logout.
- `visitor-lookup`: pemindaian QR, pengambilan detail tamu, dan penentuan aksi atau pesan error berdasarkan status tamu.
- `visitor-check-in`: pengambilan foto tamu dan pencatatan status masuk.
- `visitor-check-out`: pencatatan status keluar tamu dari hasil pemindaian.
- `error-reporting`: pencatatan error saat debug dan pengiriman notifikasi Slack saat release.

### Modified Capabilities

- Tidak ada.

## Impact

- Tidak ada perubahan pada kode aplikasi, dependensi, API, atau data.
- Baseline mencakup backend REST (`/api/token/`, `/api/token/refresh/`, `/visitor/api/detail/{code}`, `/visitor/api/{nomorvisit}/status`), penyimpanan token di secure storage, akses kamera, dan webhook Slack.
- Setelah diarsipkan atau disinkronkan, spesifikasi ini menjadi sumber kebenaran di `openspec/specs/`.
