import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guestbook/app/app.dart';
import 'package:intl/intl.dart';

const _surface = Color(0xFF111711);
const _gold = Color(0xFFC9C94F);
const _text = Color(0xFFF7F7F2);
const _muted = Color(0xFFA7AD9E);
const _border = Color(0x1FFFFFFF);

class TextValue extends StatelessWidget {
  const TextValue({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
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
      ),
    );
  }
}

class PopupScan extends ConsumerStatefulWidget {
  const PopupScan({super.key, required this.scan});
  final Scan scan;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PopupScanState();
}

class _PopupScanState extends ConsumerState<PopupScan> {
  bool _checkingOut = false;
  String? _checkoutError;

  Future<void> _openCheckInCapture() async {
    final navigator = Navigator.of(context);
    final overlayEnabled = ref.read(faceOverlayEnabled);
    final visibilityEnabled = ref.read(faceVisibilityEnabled);
    final captured = await navigator.push<File>(
      MaterialPageRoute(
        builder: (_) => FaceCapturePage(
          mode: FaceCaptureMode.checkIn,
          faceOverlayEnabled: overlayEnabled,
          faceVisibilityEnabled: visibilityEnabled,
        ),
      ),
    );
    if (!mounted || captured == null) return;

    ref.read(homeScaned.notifier).state = widget.scan;
    ref.read(photo.notifier).state = captured;
    navigator.pop();
    navigator.pushNamed('/checkin');
  }

  Future<void> _checkout() async {
    if (_checkingOut) return;
    setState(() {
      _checkingOut = true;
      _checkoutError = null;
    });

    try {
      final result =
          await HomeService().checkout(widget.scan.nomorvisit.toString());
      if (!mounted) return;
      if (result['status'] == 'success out') {
        final navigator = Navigator.of(context);
        navigator.pop();
        navigator.push(
          MaterialPageRoute(
            builder: (_) => SuccessPage(isCheckIn: false, scan: widget.scan),
          ),
        );
      } else {
        setState(() {
          _checkingOut = false;
          _checkoutError = 'Check-out tidak berhasil. Silakan coba lagi.';
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _checkingOut = false;
        _checkoutError = 'Check-out tidak berhasil. Silakan coba lagi.';
      });
    }
  }

  String get _name => widget.scan.data?.name ?? '-';

  String get _initials {
    final parts = _name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts[1].substring(0, 1))
        .toUpperCase();
  }

  String get _statusLabel {
    final status = widget.scan.data?.status;
    if (status == 'waiting') return 'WAITING';
    if (status == 'in') return 'IN';
    if (status == 'out') return 'OUT';
    return 'INVALID';
  }

  Color get _statusColor {
    final status = widget.scan.data?.status;
    if (status == 'waiting') return _gold;
    if (status == 'in') return const Color(0xFF7BDFA2);
    return _muted;
  }

  String get _errorMessage {
    if (widget.scan.data?.status == 'expired') return 'QR sudah kedaluwarsa.';
    if (widget.scan.data?.status == 'out') {
      return 'QR sudah digunakan untuk check-out.';
    }
    if (widget.scan.status == "Not Validation") {
      return 'QR memerlukan validasi.';
    }
    if (widget.scan.data?.leveloneValidation == false) {
      return 'QR memerlukan validasi level one.';
    }
    if (widget.scan.data?.validasidata == false) {
      return 'QR memerlukan validasi data.';
    }
    if (widget.scan.status == 'not found' || widget.scan.status == 'ERROR') {
      return 'QR tidak terdaftar.';
    }
    if (widget.scan.code == 'token_not_valid') {
      return 'QR tidak valid atau sudah kedaluwarsa.';
    }
    return 'QR tidak dapat digunakan lagi.';
  }

  @override
  Widget build(BuildContext context) {
    final popupWidth =
        (MediaQuery.of(context).size.width - 32).clamp(280.0, 350.0).toDouble();
    final invalid = widget.scan.error == true ||
        widget.scan.data?.leveloneValidation != true ||
        widget.scan.data?.validasidata != true;

    if (invalid) {
      return Container(
        width: popupWidth,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0x22EF4444),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.qr_code_2,
                color: Color(0xFFEF4444),
                size: 24,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'QR tidak dapat digunakan',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _text,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 12, height: 1.4),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  foregroundColor: _text,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text('Kembali'),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: popupWidth,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0x26C9C94F),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _initials,
                  style: const TextStyle(
                    color: _gold,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      toBeginningOfSentenceCase(_name) ?? _name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _text,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.scan.data?.company ?? '-',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _statusLabel,
                  style: TextStyle(
                    color: _statusColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: _border, height: 1),
          const SizedBox(height: 10),
          TextValue(
            label: 'No. kunjungan',
            value: widget.scan.nomorvisit?.toString() ?? '-',
          ),
          TextValue(
            label: 'Tipe tamu',
            value:
                toBeginningOfSentenceCase(widget.scan.data?.typevisitor) ?? '-',
          ),
          TextValue(
            label: 'Tujuan',
            value: widget.scan.data?.visitfordescription ?? '-',
          ),
          if (widget.scan.data?.status == 'out')
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'QR sudah digunakan untuk check-out.',
                style: TextStyle(
                  color: _gold,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed:
                        _checkingOut ? null : () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                      foregroundColor: _text,
                      disabledBackgroundColor:
                          Colors.white.withValues(alpha: 0.04),
                      disabledForegroundColor: _muted,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text('Kembali'),
                  ),
                ),
              ),
              if (widget.scan.data?.status == 'waiting') ...[
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _checkingOut ? null : _openCheckInCapture,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _gold,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text(
                        'Check In',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ],
              if (widget.scan.data?.status == 'in') ...[
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _checkingOut ? null : _checkout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0xFFDC2626),
                        disabledForegroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: _checkingOut
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Check Out',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (_checkoutError != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                _checkoutError!,
                style: const TextStyle(
                  color: Color(0xFFEF4444),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
