import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guestbook/app/app.dart';
import 'package:guestbook/utils/qrcode_scanner/qrcode_scanner_dialog.dart';

final homeGetScan =
    FutureProvider.family<Scan, String>((ref, nomorvisit) async {
  try {
    final service = HomeService();
    Scan scan = await service.getScan(nomorvisit);
    return scan;
  } catch (e) {
    rethrow;
  }
});

final homeScaned = StateProvider<Scan?>((ref) => null);

final photo = StateProvider<File?>((ref) => null);

final cameraFacing = StateProvider<CameraFacing>((ref) => CameraFacing.front);

final faceOverlayEnabled = StateProvider<bool>((ref) => true);

final faceVisibilityEnabled = StateProvider<bool>((ref) => true);
