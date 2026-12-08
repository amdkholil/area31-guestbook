import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:guestbook/app/auth/auth.dart';
import 'package:guestbook/utils/error_catcher.dart';
import 'package:jose/jose.dart';
import 'package:logger/logger.dart';
import 'package:http/http.dart' as http;

class AuthService {
  final _log = Logger();
  final api = dotenv.env['API'];

  Future<AuthModel?> login(
      {required String username, required String password}) async {
    try {
      Uri url = Uri.parse("$api/api/token/");

      var resp = await http.post(
        url,
        body: {'username': username, 'password': password},
      );

      _log.d(resp.body);
      if (resp.statusCode == 200 || resp.statusCode == 401) {
        var body = jsonDecode(resp.body);
        AuthModel authModel = AuthModel.fromJson(body);
        const storage = FlutterSecureStorage();

        await storage.write(key: 'access', value: authModel.access);
        await storage.write(key: 'refresh', value: authModel.refresh);

        _log.d({"access": authModel.access});
        _log.d({"refresh": authModel.refresh});

        return authModel;
      }

      return null;
    } catch (e) {
      errorCatcher(e, StackTrace.current);
      return null;
    }
  }

  Future<AuthModel?> refreshToken() async {
    try {
      const storage = FlutterSecureStorage();
      String? refresh = await storage.read(key: 'refresh');

      _log.d({"refresh": refresh});

      if (refresh == null) return null;

      Uri url = Uri.parse("$api/api/token/refresh/");

      var resp = await http.post(
        url,
        body: {'refresh': refresh},
      );

      var body = jsonDecode(resp.body);
      _log.d(body);
      if (resp.statusCode == 200) {
        AuthModel authModel = AuthModel.fromJson(body);
        await storage.write(key: 'access', value: authModel.access);
        return authModel;
      }

      return null;
    } catch (e) {
      errorCatcher(e, StackTrace.current);
      return null;
    }
  }

  Future<dynamic> autoRefrshToken(Future<http.Response> Function() func) async {
    try {
      http.Response t = await func();
      if (t.statusCode == 401) {
        await refreshToken();
        return await func();
      }

      return t;
    } catch (e) {
      errorCatcher(e, StackTrace.current);
      rethrow;
    }
  }

  Future<String?> getAccessToken() async {
    try {
      const storage = FlutterSecureStorage();
      String? access = await storage.read(key: 'access');

      if (access == null) return null;

      JsonWebToken jwt = JsonWebToken.unverified(access);

      DateTime? expiry = jwt.claims.expiry;

      _log.d({"access": access});
      _log.d({"expiry": expiry});

      _log.d(expiry != null && expiry.isBefore(DateTime.now()));

      if (expiry != null && DateTime.now().isBefore(expiry)) {
        return access;
      }

      var refresh = await refreshToken();
      return refresh?.access;
    } catch (e) {
      errorCatcher(e, StackTrace.current);
      return null;
    }
  }

  Future<bool> logout() async {
    const storage = FlutterSecureStorage();
    await storage.delete(key: 'access');
    await storage.delete(key: 'refresh');
    return true;
  }
}
