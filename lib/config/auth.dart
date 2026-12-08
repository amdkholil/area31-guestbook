import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';

class Auth {
  String? username = dotenv.env['USERNAME'];
  String? password = dotenv.env['PASSWORD'];

  String get basicAuth =>
      'Basic ${base64Encode(utf8.encode('$username:$password'))}';
}
