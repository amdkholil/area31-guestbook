import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

const int _maxDiscordContentLength = 2000;

Future<void> sendToDiscord(String? message) async {
  if (message == null || message.isEmpty) return;

  try {
    final webhook = dotenv.env['DISCORD_WEBHOOK'];
    if (webhook == null || webhook.isEmpty) {
      Logger()
          .w('DISCORD_WEBHOOK is not configured; error report was not sent.');
      return;
    }

    Uri url = Uri.parse(webhook);
    var content = message.length > _maxDiscordContentLength
        ? message.substring(0, _maxDiscordContentLength)
        : message;
    var payload = {"content": content};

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
