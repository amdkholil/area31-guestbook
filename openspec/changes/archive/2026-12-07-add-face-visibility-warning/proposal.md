# Proposal

## Why

Saat ini staf hanya mendapat status `Wajah terdeteksi` atau `Wajah tidak terdeteksi`. Wajah yang menoleh, terpotong frame, atau terlalu jauh tetap dianggap terdeteksi, sehingga kualitas foto check-in/check-out tidak konsisten. Peringatan dini membantu staf memperbaiki posisi sebelum memotret.

## What Changes

- Menambahkan evaluasi visibilitas wajah pada wajah utama: cropping, jarak, yaw, pitch, dan roll.
- Mengganti mode detektor ke `accurate` agar `headEulerAngleY` dapat diandalkan.
- Menambahkan indikator terpisah `Wajah terlihat penuh` / `Wajah terlihat sebagian` beserta alasannya.
- Peringatan bersifat **advisory**: tombol capture tetap aktif selama ada wajah valid.
- Menambahkan debounce ±500 ms agar indikator tidak berkedip.
- **Bukan** deteksi masker/niqab. Occlusion oleh masker, niqab, tangan, atau rambut akan menjadi fase terpisah dengan classifier tampilan.

## Capabilities

### New Capabilities

- Tidak ada.

### Modified Capabilities

- `face-capture`: menambahkan evaluasi dan indikator visibilitas wajah tanpa mengubah aturan deteksi, fokus wajah terbesar, atau pengambilan foto yang sudah ada.

## Impact

- **Kode:** `FaceDetectionService` memakai mode `accurate` dan membawa sudut euler; model internal wajah diperluas; evaluator visibilitas baru; UI indikator di halaman capture.
- **Test:** evaluator visibilitas dapat diuji unit tanpa perangkat.
- **Performa:** mode `accurate` lebih berat daripada `fast`; perlu diuji dan di-throttle pada tablet kiosk.
- **Backend/API:** tidak ada perubahan.
- **Kebijakan:** peringatan tidak memblokir tamu; niqab/masker tetap dapat diproses.
