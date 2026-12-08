import 'dart:io';

import 'package:guestbook/app/carousel/carousel_database.dart';
import 'package:guestbook/app/carousel/carousel_model.dart';
import 'package:logger/logger.dart';

class CarouselSyncService {
  CarouselSyncService({
    required this.database,
    required Future<List<CarouselRemoteItem>> Function() fetch,
    required Future<String?> Function(CarouselRemoteItem item) download,
    required Future<void> Function(Set<String> keepPaths) cleanup,
    Logger? logger,
  })  : _fetch = fetch,
        _download = download,
        _cleanup = cleanup,
        _logger = logger ?? Logger();

  static const lastSyncKey = 'last_sync_at';
  static const staleAfter = Duration(hours: 1);

  final CarouselDatabase database;
  final Future<List<CarouselRemoteItem>> Function() _fetch;
  final Future<String?> Function(CarouselRemoteItem item) _download;
  final Future<void> Function(Set<String> keepPaths) _cleanup;
  final Logger _logger;

  bool _isSyncing = false;

  Future<void> sync({
    bool force = false,
    void Function()? onChanged,
  }) async {
    if (_isSyncing) {
      _logger.d('Carousel sync skipped: another sync is already running.');
      return;
    }
    if (!force && !await _isStale()) {
      _logger.d('Carousel sync skipped: last sync is still fresh.');
      return;
    }

    _logger.i('Carousel sync started (force=$force).');
    _isSyncing = true;
    try {
      final remote = await _fetch();
      _logger.i('Carousel sync fetched ${remote.length} item(s).');
      final local = await database.getAll();
      final localById = {for (final item in local) item.id: item};
      final next = <CarouselItem>[];
      var downloadAttempts = 0;
      var downloadSuccesses = 0;
      var downloadFailures = 0;

      for (final item in remote) {
        final existing = localById[item.id];
        if (existing != null &&
            existing.updatedAt == item.updatedAt &&
            await File(existing.localPath).exists()) {
          final updated = existing.copyWith(
            title: item.title,
            subtitle: item.subtitle,
            sortOrder: item.sortOrder,
          );
          await database.upsert(updated);
          next.add(updated);
          onChanged?.call();
          continue;
        }

        downloadAttempts++;
        final localPath = await _download(item);
        if (localPath == null) {
          downloadFailures++;
          _logger.w(
            'Carousel item download failed: id=${item.id}, '
            'keepingExisting=${existing != null}',
          );
          if (existing != null) {
            final updated = existing.copyWith(
              title: item.title,
              subtitle: item.subtitle,
              sortOrder: item.sortOrder,
            );
            await database.upsert(updated);
            next.add(updated);
            onChanged?.call();
          }
          continue;
        }

        downloadSuccesses++;
        final saved = CarouselItem(
          id: item.id,
          title: item.title,
          subtitle: item.subtitle,
          mediaType: item.mediaType,
          localPath: localPath,
          updatedAt: item.updatedAt,
          sortOrder: item.sortOrder,
        );
        await database.upsert(saved);
        next.add(saved);
        onChanged?.call();
      }

      if (downloadAttempts > 0 && downloadSuccesses == 0 && local.isNotEmpty) {
        _logger.w(
          'Carousel sync kept the old snapshot because all downloads failed.',
        );
        return;
      }

      await database.deleteNotIn(remote.map((item) => item.id).toSet());
      await database.setMeta(lastSyncKey, DateTime.now().toIso8601String());
      await _cleanup(next.map((item) => item.localPath).toSet());
      onChanged?.call();
      _logger.i(
        'Carousel sync saved ${next.length} item(s); '
        'downloadFailures=$downloadFailures.',
      );
    } catch (error, stackTrace) {
      _logger.e(
        'Carousel sync failed; keeping local data.',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> syncIfStale({void Function()? onChanged}) =>
      sync(onChanged: onChanged);

  Future<bool> _isStale() async {
    final raw = await database.getMeta(lastSyncKey);
    if (raw == null) return true;
    final lastSync = DateTime.tryParse(raw);
    if (lastSync == null) return true;
    return DateTime.now().difference(lastSync) >= staleAfter;
  }
}
