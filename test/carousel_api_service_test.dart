import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:guestbook/app/carousel/carousel_api_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _responseBody = {
  'count': 1,
  'results': [
    {
      'id': 1,
      'title': 'Welcome',
      'subtitle': 'AREA31',
      'media_type': 'image',
      'media_url': 'https://example.com/image.jpg',
      'updated_at': '2026-12-08T10:30:00',
    },
  ],
};

void main() {
  test('fetches and parses the carousel response', () async {
    String? authorization;
    final client = MockClient((request) async {
      authorization = request.headers['Authorization'];
      return http.Response(
        jsonEncode(_responseBody),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final service = CarouselApiService(
      client: client,
      baseUrl: 'https://api.example.com',
      accessToken: () async => 'test-token',
    );

    final items = await service.fetch();

    expect(items, hasLength(1));
    expect(items.first.id, 1);
    expect(authorization, 'Bearer test-token');
    service.dispose();
  });

  test('refreshes the token and retries once after 401', () async {
    var calls = 0;
    var refreshed = false;
    final client = MockClient((request) async {
      calls++;
      if (calls == 1) return http.Response('unauthorized', 401);
      return http.Response(
        jsonEncode(_responseBody),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final service = CarouselApiService(
      client: client,
      baseUrl: 'https://api.example.com',
      accessToken: () async => 'test-token',
      refreshToken: () async {
        refreshed = true;
      },
    );

    final items = await service.fetch();

    expect(items, hasLength(1));
    expect(calls, 2);
    expect(refreshed, isTrue);
    service.dispose();
  });

  test('throws when the response is not successful', () async {
    final client = MockClient((request) async => http.Response('error', 500));
    final service = CarouselApiService(
      client: client,
      baseUrl: 'https://api.example.com',
      accessToken: () async => 'test-token',
    );

    expect(service.fetch(), throwsException);
    service.dispose();
  });
}
