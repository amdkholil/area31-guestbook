# Design

## Context

Lihat `proposal.md` untuk motivasi dan `specs/face-capture/spec.md` untuk perilaku.

Kondisi saat ini:

- `FaceDetectionService` memakai `FaceDetectorMode.fast` dan hanya mengekspos `boundingBox` melalui `FaceCandidate`.
- Badge hanya membedakan `Wajah terdeteksi` / `Wajah tidak terdeteksi`.
- `headEulerAngleY` hanya dapat diandalkan pada mode `accurate`.

## Goals / Non-Goals

**Goals:**

- Mendeteksi cropping, jarak, yaw, pitch, dan roll pada wajah utama.
- Menampilkan indikator visibilitas terpisah tanpa mengubah badge deteksi yang sudah ada.
- Peringatan bersifat advisory; capture tetap bisa dilakukan.
- Logika evaluasi dan debounce dapat diuji tanpa perangkat.

**Non-Goals:**

- Deteksi masker, niqab, tangan, atau rambut yang menutup wajah.
- Memblokir capture.
- Face recognition atau liveness.
- Perubahan backend/API.

## Decisions

### Mode detektor `accurate`

`headEulerAngleY` hanya dijamin pada mode `accurate`. Landmark, contour, dan classification tetap dimatikan karena tidak diperlukan untuk pose. Konsekuensinya deteksi lebih berat; frame diproses satu per satu seperti sekarang, dan threshold performa diuji di tablet target.

### Data pose masuk ke model internal

`FaceCandidate` diperluas dengan `yaw`, `pitch`, dan `roll` opsional. Pemetaan dari `Face.headEulerAngleY`, `headEulerAngleX`, dan `headEulerAngleZ` dilakukan saat frame diproses. Wajah tanpa nilai sudut dianggap tidak memiliki peringatan sudut.

### Evaluator terpisah dan murni

`FaceVisibilityEvaluator` menerima `FaceCandidate` + `Size` gambar dan mengembalikan daftar isu:

- `cropped`: bounding box melewati margin aman 4%.
- `tooFar`: lebar wajah < 20% lebar frame.
- `turned`: |yaw| > 25°.
- `pitched`: |pitch| > 20°.
- `tilted`: |roll| > 20°.

Evaluator tidak menyentuh UI atau kamera sehingga bisa diuji dengan data sintetis.

### Indikator terpisah dari badge deteksi

Badge `Wajah terdeteksi` / `Wajah tidak terdeteksi` tetap dipertahankan. Di bawahnya ditambahkan indikator visibilitas:

- hijau: `Wajah terlihat penuh`
- kuning: `Wajah terlihat sebagian` + semua alasan yang terdeteksi
- tidak tampil saat tidak ada wajah valid

Alternatif mengganti badge deteksi ditolak karena akan mengubah requirement lama dan mencampur dua makna.

### Debounce 500 ms

`FaceVisibilityController` menyimpan status yang sedang tampil dan kandidat status baru. Status hanya berubah setelah kandidat bertahan ±500 ms. Saat wajah hilang, indikator disembunyikan langsung. Waktu disuntikkan ke controller agar dapat diuji.

### Capture tidak diblokir

Tombol capture tetap mengikuti aturan lama: aktif jika ada wajah valid. Peringatan visibilitas tidak mengubah `onPressed`.

## Risks / Trade-offs

- **Mode accurate lebih lambat** → proses satu frame pada satu waktu, uji di tablet target, turunkan resolusi bila perlu.
- **Ambang pose bisa terlalu ketat** → konstanta mudah dituning; mulai dari 25°/20° dan evaluasi di device.
- **Pose bisa bergetar** → debounce 500 ms dan hysteresis status.
- **Bukan deteksi occlusion** → pengguna tetap bisa melihat peringatan “penuh” saat memakai masker/niqab; ini diterima untuk fase 1 dan akan ditangani classifier terpisah.
- **Nilai euler null** → tidak dianggap peringatan; indikator tetap mengikuti kondisi lain.

## Migration Plan

1. Ubah mode detektor dan bawa data euler.
2. Tambahkan evaluator + unit test.
3. Tambahkan controller debounce + unit test.
4. Tampilkan indikator di halaman capture.
5. Rollback: kembalikan mode ke `fast` dan hapus indikator; payload foto/check-in tidak terpengaruh.

## Open Questions

- Ambang final perlu ditentukan setelah uji device pada tablet kiosk.
- Apakah fase 2 (classifier masker/niqab) akan memakai model yang sama atau model terpisah per kelas.
