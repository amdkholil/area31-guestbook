import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:guestbook/app/app.dart';
import 'package:guestbook/config/auth.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import 'package:http/http.dart' as http;

class HomeService {
  final log = Logger();
  String? api = dotenv.env['API'];
  String? auth = Auth().basicAuth;

  Future<Scan> getScan(String nomorvisit) async {
    try {
      Uri uri = Uri.parse('$api/visitor/api/detail/$nomorvisit');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': '$auth',
          'Accept': 'application/json',
        },
      );
      if (response.statusCode == 404) {
        return Scan(error: true, status: 'not found');
      }

      var body = jsonDecode(response.body);
      log.d(body);
      Scan scan = Scan.fromJson(body);
      return scan;
    } catch (e) {
      log.e(e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> checkin(String nomorvisit, File photo) async {
    try {
      Uri uri = Uri.parse("$api/visitor/api/$nomorvisit/status");

      Uint8List photoBytes = await photo.readAsBytes();
      String photoData = base64Encode(photoBytes);
      Map<String, String> payload = {
        'status': 'in',
        'photo_data': photoData,
        'checkin_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
      };
      log.d(payload);

      final response = await http.put(
        uri,
        body: jsonEncode(payload),
        headers: {
          'Connection': 'Keep-Alive',
          'Content-Type': 'application/json',
          'Accept-Encoding': 'gzip, deflate, br',
          'Timeout': '120000',
          'Authorization': '$auth',
        },
      );
      var body = jsonDecode(response.body);
      log.d(body);
      return body;
    } catch (e) {
      log.e(e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> checkout(String nomorvisit, File photo) async {
    try {
      Uri uri = Uri.parse("$api/visitor/api/$nomorvisit/status");

      Uint8List photoBytes = await photo.readAsBytes();
      String photoData = base64Encode(photoBytes);
      Map<String, String> payload = {
        'status': 'out',
        'photo_data': photoData,
        'checkin_out': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
      };
      log.d(payload);

      final response = await http.put(
        uri,
        body: jsonEncode(payload),
        headers: {
          'Connection': 'Keep-Alive',
          'Content-Type': 'application/json',
          'Accept-Encoding': 'gzip, deflate, br',
          'Timeout': '120000',
          'Authorization': '$auth',
        },
      );
      var body = jsonDecode(response.body);
      log.d(body);
      return body;
    } catch (e) {
      log.e(e);
      rethrow;
    }
  }
}
