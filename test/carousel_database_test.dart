import 'package:flutter_test/flutter_test.dart';
import 'package:guestbook/app/carousel/carousel_database.dart';
import 'package:guestbook/app/carousel/carousel_model.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

CarouselItem _item(int id,
    {int order = 0, String updatedAt = '2026-12-08T10:30:00'}) {
  return CarouselItem(
    id: id,
    title: 'Title $id',
    subtitle: 'Subtitle $id',
    mediaType: CarouselMediaType.image,
    localPath: '/tmp/carousel-$id.jpg',
    updatedAt: updatedAt,
    sortOrder: order,
  );
}

void main() {
  sqfliteFfiInit();

  late CarouselDatabase database;

  setUp(() {
    database = CarouselDatabase(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('stores and returns items ordered by sort_order', () async {
    await database.replaceAll([_item(2, order: 1), _item(1, order: 0)]);

    final items = await database.getAll();

    expect(items.map((item) => item.id), [1, 2]);
    expect(items.first.title, 'Title 1');
  });

  test('replaces the whole snapshot', () async {
    await database.replaceAll([_item(1), _item(2)]);
    await database.replaceAll([_item(3)]);

    final items = await database.getAll();

    expect(items.map((item) => item.id), [3]);
  });

  test('reads and writes metadata', () async {
    expect(await database.getMeta('last_sync_at'), isNull);

    await database.setMeta('last_sync_at', '2026-12-08T11:00:00');

    expect(await database.getMeta('last_sync_at'), '2026-12-08T11:00:00');
  });
}
