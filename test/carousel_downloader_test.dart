import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:guestbook/app/carousel/carousel_media_downloader.dart';
import 'package:guestbook/app/carousel/carousel_model.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _item = CarouselRemoteItem(
  id: 1,
  title: 'Test',
  mediaType: CarouselMediaType.image,
  mediaUrl: 'https://example.com/image.jpg',
  updatedAt: '2026-12-08T10:30:00',
  sortOrder: 0,
);

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('carousel-download-');
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  test('downloads media to a local file', () async {
    final client = MockClient((request) async {
      return http.Response.bytes(
        [1, 2, 3, 4],
        200,
        headers: {'content-type': 'image/jpeg'},
      );
    });
    final downloader = CarouselMediaDownloader(
      client: client,
      directoryProvider: () async => tempDir,
    );

    final path = await downloader.download(_item);

    expect(path, isNotNull);
    expect(await File(path!).exists(), isTrue);
    expect(path, endsWith('.jpg'));
    downloader.dispose();
  });

  test('returns null for a non-success response', () async {
    final client = MockClient((request) async => http.Response('nope', 404));
    final downloader = CarouselMediaDownloader(
      client: client,
      directoryProvider: () async => tempDir,
    );

    expect(await downloader.download(_item), isNull);
    downloader.dispose();
  });

  test('removes files that are not referenced anymore', () async {
    final cacheDir = Directory('${tempDir.path}/carousel')..createSync();
    final keep = File('${cacheDir.path}/keep.jpg')..writeAsBytesSync([1]);
    final orphan = File('${cacheDir.path}/orphan.jpg')..writeAsBytesSync([2]);
    final downloader = CarouselMediaDownloader(
      client: MockClient((request) async => http.Response('', 200)),
      directoryProvider: () async => tempDir,
    );

    await downloader.cleanup({keep.path});

    expect(keep.existsSync(), isTrue);
    expect(orphan.existsSync(), isFalse);
    downloader.dispose();
  });
}
