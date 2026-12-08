# Spec Delta

## Purpose

Memastikan kegagalan runtime tercatat untuk diagnosis tanpa mengganggu pengalaman tamu atau menghentikan aplikasi.

## ADDED Requirements

### Requirement: Pencatatan error saat debug

Pada build debug, aplikasi SHALL menulis pesan error dan stack trace ke log aplikasi lokal dan SHALL NOT mengirim notifikasi Slack.

#### Scenario: Error terjadi pada build debug

- **WHEN** terjadi error saat aplikasi berjalan dalam mode debug
- **THEN** aplikasi mencatat error dan stack trace di log lokal tanpa mengirim notifikasi Slack

### Requirement: Notifikasi Slack saat release

Pada build release, aplikasi SHALL mengirim pesan error beserta 300 karakter pertama stack trace ke webhook Slack yang dikonfigurasi.

#### Scenario: Error terjadi pada build release

- **WHEN** terjadi error saat aplikasi berjalan dalam mode release
- **THEN** aplikasi mengirim pesan error dan potongan stack trace ke webhook Slack

### Requirement: Kegagalan notifikasi tidak menghentikan aplikasi

Jika pengiriman notifikasi Slack gagal, aplikasi SHALL menekan kegagalan tersebut dan SHALL tetap berjalan.

#### Scenario: Slack tidak dapat dihubungi

- **WHEN** pengiriman notifikasi ke Slack gagal
- **THEN** aplikasi tidak berhenti dan operasi yang sedang berjalan tetap dapat dilanjutkan
