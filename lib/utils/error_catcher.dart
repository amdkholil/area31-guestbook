import 'package:flutter/foundation.dart';
import 'package:guestbook/utils/send_to_discord.dart';
import 'package:logger/logger.dart';

void errorCatcher(Object error, StackTrace? stackTrace) {
  if (kDebugMode == true) {
    Logger().e(error, stackTrace: stackTrace);
    return;
  }

  final trace = stackTrace?.toString() ?? '';
  final truncatedTrace = trace.length > 300 ? trace.substring(0, 300) : trace;
  sendToDiscord("$error\n$truncatedTrace");
}
