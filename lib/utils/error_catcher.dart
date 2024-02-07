import 'package:flutter/foundation.dart';
import 'package:guestbook/utils/send_to_slack.dart';
import 'package:logger/logger.dart';

void errorCatcher(Object error, StackTrace? stackTrace) {
  if (kDebugMode == true) {
    Logger().e(error, stackTrace: stackTrace);
  } else {
    sendToSlack("$error\n${stackTrace.toString().substring(0, 300)}");
  }
}
