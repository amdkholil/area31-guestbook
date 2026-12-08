import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:guestbook/app/carousel/carousel_database.dart';
import 'package:guestbook/app/carousel/carousel_model.dart';
import 'package:guestbook/app/carousel/carousel_sync_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

CarouselRemoteItem _remote(int id, {String updatedAt = '2026-12-08T10:30:00'}) {
  return CarouselRemoteItem(
    id: id,
    title: 'Remote $id',
    subtitle: 'Subtitle $id',
    mediaType: CarouselMediaType.image,
    mediaUrl: 'https://example.com/$id.jpg',
    updatedAt: updatedAt,
    sortOrder: id - 1,
  );
}

void main() {
  sqfliteFfiInit();

  late CarouselDatabase database;
  late Directory tempDir;
  late List<int> downloads;
  late List<Set<String>> cleanups;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('carousel-sync-');
    database = CarouselDatabase(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    downloads = [];
    cleanups = [];
  });

  tearDown(() async {
    await database.close();
    await tempDir.delete(recursive: true);
  });

  CarouselSyncService buildService({
    required Future<List<CarouselRemoteItem>> Function() fetch,
    Future<String?> Function(CarouselRemoteItem item)? download,
  }) {
    return CarouselSyncService(
      database: database,
      fetch: fetch,
      download: download ??
          (item) async {
            downloads.add(item.id);
            final file = File('${tempDir.path}/${item.id}.jpg');
            await file.writeAsString('media');
            return file.path;
          },
      cleanup: (keep) async {
        cleanups.add(keep);
      },
    );
  }

  Future<CarouselItem> seedItem(int id,
      {String updatedAt = '2026-12-08T10:30:00'}) async {
    final file = File('${tempDir.path}/seed-$id.jpg');
    await file.writeAsString('old');
    final item = CarouselItem(
      id: id,
      title: 'Local $id',
      mediaType: CarouselMediaType.image,
      localPath: file.path,
      updatedAt: updatedAt,
      sortOrder: 0,
    );
    await database.replaceAll([item]);
    return item;
  }

  test('downloads new items and stores them', () async {
    final service = buildService(fetch: () async => [_remote(1)]);

    await service.sync(force: true);

    final items = await database.getAll();
    expect(items.map((item) => item.id), [1]);
    expect(downloads, [1]);
    expect(await database.getMeta(CarouselSyncService.lastSyncKey), isNotNull);
  });

  test('does not download unchanged items with an existing file', () async {
    await seedItem(1);
    final service = buildService(fetch: () async => [_remote(1)]);

    await service.sync(force: true);

    expect(downloads, isEmpty);
    expect((await database.getAll()).length, 1);
  });

  test('redownloads items whose updated_at changed', () async {
    await seedItem(1, updatedAt: '2026-12-08T09:00:00');
    final service = buildService(
      fetch: () async => [_remote(1, updatedAt: '2026-12-08T10:30:00')],
    );

    await service.sync(force: true);

    expect(downloads, [1]);
    expect((await database.getAll()).first.updatedAt, '2026-12-08T10:30:00');
  });

  test('deletes local items missing from the snapshot', () async {
    await seedItem(1);
    final service = buildService(fetch: () async => []);

    await service.sync(force: true);

    expect(await database.getAll(), isEmpty);
    expect(cleanups.last, isEmpty);
  });

  test('keeps local items when fetch fails', () async {
    await seedItem(1);
    final service = buildService(fetch: () async => throw Exception('offline'));

    await service.sync(force: true);

    expect((await database.getAll()).map((item) => item.id), [1]);
  });

  test('keeps the old snapshot when all new downloads fail', () async {
    await seedItem(1);
    final service = buildService(
      fetch: () async => [_remote(2)],
      download: (item) async {
        downloads.add(item.id);
        return null;
      },
    );

    await service.sync(force: true);

    expect((await database.getAll()).map((item) => item.id), [1]);
  });

  test('skips sync when the last sync is still fresh', () async {
    await database.setMeta(
      CarouselSyncService.lastSyncKey,
      DateTime.now().toIso8601String(),
    );
    var fetchCount = 0;
    final service = buildService(fetch: () async {
      fetchCount++;
      return [];
    });

    await service.syncIfStale();

    expect(fetchCount, 0);
  });

  test('runs sync when the last sync is stale', () async {
    await database.setMeta(
      CarouselSyncService.lastSyncKey,
      DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
    );
    var fetchCount = 0;
    final service = buildService(fetch: () async {
      fetchCount++;
      return [];
    });

    await service.syncIfStale();

    expect(fetchCount, 1);
  });

  test('notifies after saving downloaded items', () async {
    var changes = 0;
    final service = buildService(fetch: () async => [_remote(1), _remote(2)]);

    await service.sync(
      force: true,
      onChanged: () => changes++,
    );

    expect(changes, greaterThanOrEqualTo(2));
  });

  test('does not run two syncs concurrently', () async {
    final completer = Completer<List<CarouselRemoteItem>>();
    var fetchCount = 0;
    final service = buildService(fetch: () {
      fetchCount++;
      return completer.future;
    });

    final first = service.sync(force: true);
    final second = service.sync(force: true);
    completer.complete([]);
    await Future.wait([first, second]);

    expect(fetchCount, 1);
  });
}
