import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guestbook/app/app.dart';
import 'package:guestbook/app/common/app_background.dart';
import 'package:intl/intl.dart';
import 'package:rounded_loading_button_plus/rounded_loading_button.dart';

const _bg = Color(0xFF070B08);
const _surface = Color(0xFF111711);
const _gold = Color(0xFFC9C94F);
const _text = Color(0xFFF7F7F2);
const _muted = Color(0xFFA7AD9E);

class CheckInPage extends ConsumerStatefulWidget {
  const CheckInPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CheckInPageState();
}

class _CheckInPageState extends ConsumerState<CheckInPage> {
  RoundedLoadingButtonController btnCtrl = RoundedLoadingButtonController();

  Future<void> _retake() async {
    final result = await Navigator.push<File>(
      context,
      MaterialPageRoute(
        builder: (_) => FaceCapturePage(
          mode: FaceCaptureMode.checkIn,
          faceOverlayEnabled: ref.read(faceOverlayEnabled),
          faceVisibilityEnabled: ref.read(faceVisibilityEnabled),
        ),
      ),
    );
    if (result == null || !mounted) return;
    ref.read(photo.notifier).state = result;
    setState(() {});
  }

  Future<void> _confirm(Scan scan, File photo) async {
    try {
      final result =
          await HomeService().checkin(scan.nomorvisit.toString(), photo);
      if (!mounted) return;
      if (result['status'] == 'success in') {
        btnCtrl.success();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => SuccessPage(isCheckIn: true, scan: scan),
          ),
        );
      } else {
        btnCtrl.error();
        _showError();
      }
    } catch (_) {
      if (!mounted) return;
      btnCtrl.error();
      _showError();
    }
  }

  void _showError() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Gagal', style: TextStyle(color: _text)),
        content: const Text(
          'Check-in tidak berhasil. Silakan coba lagi.',
          style: TextStyle(color: _muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    ).whenComplete(btnCtrl.reset);
  }

  void _goHome() {
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final scan = ref.watch(homeScaned);
    final photoFile = ref.watch(photo);

    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return Scaffold(
      backgroundColor: _bg,
      body: AppBackground(
        child: SafeArea(
          child: photoFile == null
              ? _buildMissingPhoto()
              : isLandscape
                  ? _buildLandscape(scan, photoFile)
                  : _buildPortrait(scan, photoFile),
        ),
      ),
    );
  }

  Widget _buildPortrait(Scan? scan, File photoFile) {
    return Column(
      children: [
        _buildTopBar(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPhoto(photoFile),
                const SizedBox(height: 16),
                _buildSummary(scan),
                const SizedBox(height: 8),
                _buildRetakeButton(),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
          child: _buildConfirmButton(scan, photoFile),
        ),
      ],
    );
  }

  Widget _buildLandscape(Scan? scan, File photoFile) {
    return Column(
      children: [
        _buildTopBar(),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 8, 16),
                  child: _buildPhoto(photoFile, height: double.infinity),
                ),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 20, 16),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSummary(scan),
                              const SizedBox(height: 8),
                              _buildRetakeButton(),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildConfirmButton(scan, photoFile),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRetakeButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: _retake,
        icon: const Icon(Icons.refresh, size: 18),
        label: const Text(
          'Ambil Ulang Foto',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: _text,
          backgroundColor: Colors.white.withValues(alpha: 0.04),
          side: const BorderSide(
            color: Color(0x33FFFFFF),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmButton(Scan? scan, File photoFile) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: RoundedLoadingButton(
        controller: btnCtrl,
        color: _gold,
        valueColor: Colors.black,
        onPressed: () => _confirm(scan!, photoFile),
        child: const Text(
          'KONFIRMASI CHECK IN',
          style: TextStyle(
            color: Colors.black,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: _goHome,
            icon: const Icon(Icons.close, color: _text),
            tooltip: 'Tutup',
          ),
          const Expanded(
            child: Center(
              child: Text(
                'Konfirmasi Check In',
                style: TextStyle(
                  color: _text,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildPhoto(File photo, {double? height}) {
    return Container(
      width: double.infinity,
      height: height ?? 360,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.file(photo, fit: BoxFit.cover),
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFF22C55E),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(Scan? scan) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            toBeginningOfSentenceCase(scan?.data?.name ?? '-') ?? '-',
            style: const TextStyle(
              color: _text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            scan?.data?.company ?? '-',
            style: const TextStyle(color: _muted, fontSize: 11),
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0x1FFFFFFF), height: 1),
          const SizedBox(height: 10),
          TextValue(
            label: 'No. kunjungan',
            value: scan?.nomorvisit?.toString() ?? '-',
          ),
          TextValue(
            label: 'Tujuan',
            value: scan?.data?.visitfordescription ?? '-',
          ),
        ],
      ),
    );
  }

  Widget _buildMissingPhoto() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Foto tamu belum tersedia.',
              style: TextStyle(color: _text),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _goHome,
              child: const Text('Kembali ke Home'),
            ),
          ],
        ),
      ),
    );
  }
}
