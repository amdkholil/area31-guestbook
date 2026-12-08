import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:guestbook/app/auth/auth_service.dart';
import 'package:guestbook/app/carousel/carousel_model.dart';
import 'package:http/http.dart' as http;

class CarouselApiService {
  CarouselApiService({
    http.Client? client,
    String? baseUrl,
    Future<String?> Function()? accessToken,
    Future<void> Function()? refreshToken,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl,
        _accessToken = accessToken ?? (() => AuthService().getAccessToken()),
        _refreshToken = refreshToken ??
            (() async {
              await AuthService().refreshToken();
            });

  final http.Client _client;
  final String? _baseUrl;
  final Future<String?> Function() _accessToken;
  final Future<void> Function() _refreshToken;

  Future<List<CarouselRemoteItem>> fetch() async {
    final api = _baseUrl ?? dotenv.env['API'];
    if (api == null || api.isEmpty) {
      throw StateError('API base URL is not configured');
    }

    final uri = Uri.parse('$api/api/kiosk/carousel');
    var token = await _accessToken();
    var response = await _request(uri, token);

    if (response.statusCode == 401) {
      await _refreshToken();
      token = await _accessToken();
      response = await _request(uri, token);
    }

    if (response.statusCode != 200) {
      throw Exception('Carousel API returned ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Carousel response is not an object');
    }
    return CarouselParser.parseResults(decoded);
  }

  Future<http.Response> _request(Uri uri, String? token) {
    return _client.get(
      uri,
      headers: {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
  }

  void dispose() {
    _client.close();
  }
}
