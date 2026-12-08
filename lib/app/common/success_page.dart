import 'package:flutter/material.dart';
import 'package:guestbook/app/scan/scan.dart';
import 'package:intl/intl.dart';

const _bg = Color(0xFF070B08);
const _surface = Color(0xFF111711);
const _gold = Color(0xFFC9C94F);
const _text = Color(0xFFF7F7F2);
const _muted = Color(0xFFA7AD9E);

class SuccessPage extends StatelessWidget {
  const SuccessPage({
    super.key,
    required this.isCheckIn,
    this.scan,
  });

  final bool isCheckIn;
  final Scan? scan;

  void _goHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final visitorName = scan?.data?.name ?? 'Tamu';
    final time = DateFormat('HH:mm').format(DateTime.now());

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
              child: Row(
                children: [
                  Image.asset(
                    'assets/img/logo_small.png',
                    width: 110,
                    fit: BoxFit.contain,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => _goHome(context),
                    icon: const Icon(Icons.close, color: _text),
                    tooltip: 'Tutup',
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Column(
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(
                        color: Color(0xFF22C55E),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      isCheckIn ? 'Check In Berhasil' : 'Check Out Berhasil',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _text,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isCheckIn
                          ? 'Selamat datang, $visitorName.'
                          : 'Terima kasih, $visitorName.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: _muted, fontSize: 13),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _InfoRow(
                            label: 'Waktu',
                            value: 'Hari ini • $time',
                          ),
                          const SizedBox(height: 12),
                          _InfoRow(
                            label: 'No. kunjungan',
                            value: scan?.nomorvisit?.toString() ?? '-',
                          ),
                          const SizedBox(height: 12),
                          _InfoRow(
                            label: 'Tujuan',
                            value: scan?.data?.visitfordescription ?? '-',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: SizedBox(
                width: double.infinity,
                height: 64,
                child: ElevatedButton(
                  onPressed: () => _goHome(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: const Text(
                    'KEMBALI KE HOME',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: _muted, fontSize: 9),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(color: _text, fontSize: 11),
        ),
      ],
    );
  }
}
