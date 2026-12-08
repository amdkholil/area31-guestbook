import 'dart:io';

import 'package:guestbook/app/carousel/carousel_model.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class CarouselMediaDownloader {
  CarouselMediaDownloader({
    http.Client? client,
    Future<Directory> Function()? directoryProvider,
    Logger? logger,
  })  : _client = client ?? http.Client(),
        _directoryProvider = directoryProvider,
        _logger = logger ?? Logger();

  static const maxBytes = 100 * 1024 * 1024;

  final http.Client _client;
  final Future<Directory> Function()? _directoryProvider;
  final Logger _logger;

  Future<Directory> _directory() async {
    final base = _directoryProvider != null
        ? await _directoryProvider()
        : await getApplicationSupportDirectory();
    final directory = Directory(p.join(base.path, 'carousel'));
    await directory.create(recursive: true);
    return directory;
  }

  Future<String?> download(CarouselRemoteItem item) async {
    final uri = Uri.tryParse(item.mediaUrl);
    _logger.d("download from : ${uri?.host}${uri?.path}");
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return null;
    }

    final directory = await _directory();
    _logger.i(
      'Carousel media download start: id=${item.id}, '
      'type=${item.mediaType.name}, host=${uri.host}',
    );

    final request = http.Request('GET', uri);
    final response = await _client.send(request);

    if (response.statusCode != 200) {
      _logger.w(
        'Carousel media download failed: id=${item.id}, '
        'status=${response.statusCode}',
      );
      return null;
    }

    final contentLength = response.contentLength ?? 0;
    if (contentLength > maxBytes) {
      _logger.w(
        'Carousel media exceeds the size limit: id=${item.id}, '
        'bytes=$contentLength, max=$maxBytes',
      );
      return null;
    }

    final contentType =
        response.headers['content-type']?.split(';').first.trim().toLowerCase();
    final extension = _extensionFor(contentType, uri.path, item.mediaType);
    final timestamp = item.updatedAt.replaceAll(RegExp(r'[^0-9A-Za-z]'), '');
    final name =
        '${item.id}_${timestamp.isEmpty ? DateTime.now().millisecondsSinceEpoch : timestamp}.$extension';
    final finalFile = File(p.join(directory.path, name));
    final tempFile = File('${finalFile.path}.tmp');

    _logger.d(
      'Carousel media response: id=${item.id}, status=${response.statusCode}, '
      'contentType=${contentType ?? "unknown"}, '
      'bytes=${contentLength > 0 ? contentLength : "unknown"}',
    );

    if (await tempFile.exists()) {
      await tempFile.delete();
    }

    final sink = tempFile.openWrite();
    var received = 0;
    var lastLoggedPercent = 0;
    try {
      await for (final chunk in response.stream) {
        received += chunk.length;
        if (received > maxBytes) {
          await sink.close();
          await tempFile.delete();
          _logger.w(
            'Carousel media exceeds the size limit while downloading: '
            'id=${item.id}, bytes=$received',
          );
          return null;
        }
        sink.add(chunk);

        if (contentLength > 0) {
          final percent = (received * 100 / contentLength).floor();
          if (percent >= lastLoggedPercent + 25) {
            lastLoggedPercent = percent;
            _logger.d('Carousel media progress: id=${item.id}, $percent%');
          }
        }
      }
      await sink.close();
    } catch (error) {
      try {
        await sink.close();
      } catch (_) {
        // Ignore a second close error.
      }
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      _logger.e('Carousel media download failed: id=${item.id}', error: error);
      return null;
    }

    if (await finalFile.exists()) {
      await finalFile.delete();
    }
    await tempFile.rename(finalFile.path);
    _logger.i(
      'Carousel media download complete: id=${item.id}, '
      'bytes=$received, path=${finalFile.path}',
    );
    return finalFile.path;
  }

  Future<void> cleanup(Set<String> keepPaths) async {
    final directory = await _directory();
    var deleted = 0;
    await for (final entity in directory.list()) {
      if (entity is File && !keepPaths.contains(entity.path)) {
        try {
          await entity.delete();
          deleted++;
        } catch (error) {
          _logger
              .w('Could not delete carousel cache file ${entity.path}: $error');
        }
      }
    }
    if (deleted > 0) {
      _logger.d('Carousel cache cleanup removed $deleted file(s)');
    }
  }

  String _extensionFor(
    String? contentType,
    String path,
    CarouselMediaType mediaType,
  ) {
    switch (contentType) {
      case 'image/jpeg':
        return 'jpg';
      case 'image/png':
        return 'png';
      case 'image/webp':
        return 'webp';
      case 'image/gif':
        return 'gif';
      case 'video/mp4':
        return 'mp4';
      case 'video/webm':
        return 'webm';
      case 'video/quicktime':
        return 'mov';
    }

    final extension = p.extension(path).replaceFirst('.', '').toLowerCase();
    const imageExtensions = {'jpg', 'jpeg', 'png', 'webp', 'gif'};
    const videoExtensions = {'mp4', 'webm', 'mov', 'm4v'};
    if (mediaType == CarouselMediaType.image &&
        imageExtensions.contains(extension)) {
      return extension == 'jpeg' ? 'jpg' : extension;
    }
    if (mediaType == CarouselMediaType.video &&
        videoExtensions.contains(extension)) {
      return extension;
    }
    return mediaType == CarouselMediaType.video ? 'mp4' : 'jpg';
  }

  void dispose() {
    _client.close();
  }
}
