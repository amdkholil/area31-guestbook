// import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

Future<void> sendToSlack(String? message) async {
  if (message != null) {
    try {
      Uri url = Uri.parse("https://hooks.slack.com/services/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");
      var payload = {"text": message};

      var resp = await http.post(
        url,
        body: jsonEncode(payload),
        headers: {'Content-Type': 'application/json'},
      );
      Logger().d(resp.body);
    } catch (e) {
      Logger().e(e);
    }
  }
}
