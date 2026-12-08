import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guestbook/app/carousel/carousel_api_service.dart';
import 'package:guestbook/app/carousel/carousel_database.dart';
import 'package:guestbook/app/carousel/carousel_media_downloader.dart';
import 'package:guestbook/app/carousel/carousel_model.dart';
import 'package:guestbook/app/carousel/carousel_sync_service.dart';

final carouselDatabaseProvider = Provider<CarouselDatabase>((ref) {
  final database = CarouselDatabase();
  ref.onDispose(() {
    database.close();
  });
  return database;
});

final carouselApiProvider = Provider<CarouselApiService>((ref) {
  final service = CarouselApiService();
  ref.onDispose(service.dispose);
  return service;
});

final carouselDownloaderProvider = Provider<CarouselMediaDownloader>((ref) {
  final downloader = CarouselMediaDownloader();
  ref.onDispose(downloader.dispose);
  return downloader;
});

final carouselSyncServiceProvider = Provider<CarouselSyncService>((ref) {
  final database = ref.watch(carouselDatabaseProvider);
  final api = ref.watch(carouselApiProvider);
  final downloader = ref.watch(carouselDownloaderProvider);
  return CarouselSyncService(
    database: database,
    fetch: api.fetch,
    download: downloader.download,
    cleanup: downloader.cleanup,
  );
});

final carouselItemsProvider = FutureProvider<List<CarouselItem>>((ref) async {
  final database = ref.watch(carouselDatabaseProvider);
  return database.getAll();
});
