# Spec Delta: visitor-check-out

## MODIFIED Requirements

### Requirement: Ketersediaan check-out

Aplikasi SHALL menawarkan check-out hanya untuk tamu yang statusnya saat ini in, langsung dari hasil pemindaian tamu. Tombol Check Out SHALL berwarna merah.

#### Scenario: Tamu sedang berada di lokasi

- **WHEN** data tamu hasil pindai memiliki status in
- **THEN** aplikasi menampilkan tombol Check Out berwarna merah

#### Scenario: Status tamu bukan in

- **WHEN** data tamu hasil pindai memiliki status selain in
- **THEN** aplikasi tidak menampilkan tombol Check Out

### Requirement: Pengiriman check-out

Ketika staf menekan tombol Check Out, aplikasi SHALL mengirim status tamu out dan waktu check-out dalam waktu lokal perangkat dengan format `yyyy-MM-dd HH:mm:ss` ke endpoint status tamu tanpa field `photo_data`. Selama permintaan berlangsung, aplikasi SHALL menonaktifkan aksi check-out dan menampilkan indikator loading.

#### Scenario: Konfirmasi check-out

- **WHEN** staf menekan tombol Check Out pada tamu berstatus in
- **THEN** aplikasi mengirim status out dan waktu check-out tanpa field `photo_data` ke endpoint status tamu

#### Scenario: Permintaan sedang berjalan

- **WHEN** permintaan check-out belum selesai
- **THEN** tombol Check Out nonaktif dan menampilkan indikator loading

### Requirement: Hasil check-out

Aplikasi SHALL menampilkan halaman sukses check-out ketika backend membalas dengan status `success out`, lalu staf dapat kembali ke Home. Untuk respons lain atau kegagalan jaringan, aplikasi SHALL menampilkan pesan error di popup dan mempertahankan status tamu in. Setelah check-out berhasil, tamu SHALL tidak lagi ditawari aksi check-in maupun check-out pada pemindaian berikutnya.

#### Scenario: Check-out berhasil

- **WHEN** backend membalas dengan status `success out`
- **THEN** aplikasi menampilkan halaman sukses check-out dan tamu tidak lagi memiliki aksi pada pemindaian berikutnya

#### Scenario: Check-out gagal

- **WHEN** backend membalas dengan status selain `success out` atau permintaan gagal
- **THEN** aplikasi menampilkan pesan error di popup dan status tamu tetap in

## REMOVED Requirements

### Requirement: Pengambilan foto check-out

**Reason**: Check-out tidak lagi memerlukan foto; backend menerima status `out` tanpa `photo_data`, sehingga alur langsung dari popup menghemat waktu dan tidak menimpa foto check-in.

**Migration**: Hapus `FaceCapturePage`/`FaceCaptureMode.checkOut`, `CheckOutPage`, dan route `/checkout` untuk check-out; face capture tetap dipakai untuk check-in.
