import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guestbook/app/app.dart';

final homeGetScan = FutureProvider.family<Scan, String>((ref, nomorvisit) async {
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
