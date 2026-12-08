import 'package:guestbook/app/carousel/carousel_model.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class CarouselDatabase {
  CarouselDatabase({
    DatabaseFactory? factory,
    String? path,
  })  : _factory = factory ?? databaseFactory,
        _path = path;

  static const _databaseName = 'area31_carousel.db';
  static const _itemsTable = 'carousel_items';
  static const _metaTable = 'carousel_meta';

  final DatabaseFactory _factory;
  final String? _path;
  Database? _database;

  Future<Database> _open() async {
    if (_database != null) return _database!;
    final path = _path ?? p.join(await getDatabasesPath(), _databaseName);
    _database = await _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $_itemsTable (
              remote_id INTEGER PRIMARY KEY,
              title TEXT NOT NULL,
              subtitle TEXT,
              media_type TEXT NOT NULL,
              local_path TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              sort_order INTEGER NOT NULL,
              synced_at TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE $_metaTable (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            )
          ''');
        },
      ),
    );
    return _database!;
  }

  Future<List<CarouselItem>> getAll() async {
    final db = await _open();
    final rows = await db.query(_itemsTable, orderBy: 'sort_order ASC');
    final items = <CarouselItem>[];
    for (final row in rows) {
      try {
        items.add(CarouselItem.fromMap(row));
      } catch (_) {
        // Ignore rows that cannot be parsed; the next sync will repair them.
      }
    }
    return items;
  }

  Future<CarouselItem?> getById(int id) async {
    final db = await _open();
    final rows = await db.query(
      _itemsTable,
      where: 'remote_id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CarouselItem.fromMap(rows.first);
  }

  Future<void> upsert(CarouselItem item) async {
    final db = await _open();
    await db.insert(
      _itemsTable,
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteNotIn(Set<int> ids) async {
    final db = await _open();
    final rows = await db.query(_itemsTable, columns: ['remote_id']);
    for (final row in rows) {
      final id = row['remote_id'] as int;
      if (!ids.contains(id)) {
        await db.delete(
          _itemsTable,
          where: 'remote_id = ?',
          whereArgs: [id],
        );
      }
    }
  }

  Future<void> replaceAll(List<CarouselItem> items) async {
    final db = await _open();
    await db.transaction((txn) async {
      await txn.delete(_itemsTable);
      for (final item in items) {
        await txn.insert(
          _itemsTable,
          item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<String?> getMeta(String key) async {
    final db = await _open();
    final rows = await db.query(
      _metaTable,
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> setMeta(String key, String value) async {
    final db = await _open();
    await db.insert(
      _metaTable,
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> close() async {
    final database = _database;
    _database = null;
    await database?.close();
  }
}
