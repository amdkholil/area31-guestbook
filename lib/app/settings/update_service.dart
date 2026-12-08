import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class UpdateInfo {
  const UpdateInfo({
    required this.tag,
    required this.version,
    required this.buildNumber,
    required this.downloadUrl,
    required this.sizeBytes,
    required this.releaseUrl,
  });

  final String tag;
  final String version;
  final int buildNumber;
  final String downloadUrl;
  final int sizeBytes;
  final String releaseUrl;
}

class UpdateService {
  static const repository = 'amdkholil/area31-guestbook';

  Future<UpdateInfo?> check() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final currentBuild = int.tryParse(packageInfo.buildNumber) ?? 0;

    final response = await http.get(
      Uri.parse('https://api.github.com/repos/$repository/releases/latest'),
      headers: {
        'Accept': 'application/vnd.github+json',
        'User-Agent': 'area31-guestbook',
      },
    );

    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw Exception('GitHub API error ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final tag = data['tag_name'] as String? ?? '';
    final buildMatch = RegExp(r'[+-](\d+)$').firstMatch(tag);
    final remoteBuild = int.tryParse(buildMatch?.group(1) ?? '') ?? 0;
    if (remoteBuild <= currentBuild) return null;

    final assets =
        (data['assets'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final apk = selectApkAsset(assets, await _supportedAbis());

    final downloadUrl = apk?['browser_download_url'] as String?;
    if (downloadUrl == null) return null;

    final version = tag
        .replaceFirst(RegExp(r'[+-]\d+$'), '')
        .replaceFirst(RegExp(r'^v'), '');

    return UpdateInfo(
      tag: tag,
      version: version,
      buildNumber: remoteBuild,
      downloadUrl: downloadUrl,
      sizeBytes: apk?['size'] as int? ?? 0,
      releaseUrl: data['html_url'] as String? ?? '',
    );
  }

  Future<List<String>> _supportedAbis() async {
    if (!Platform.isAndroid) return const [];
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      return info.supportedAbis;
    } catch (_) {
      return const [];
    }
  }

  /// Picks the release asset that matches the device ABI.
  ///
  /// Release assets are named `area31-guestbook-<tag>-<abi>.apk`, for example
  /// `area31-guestbook-v1.3.0+2-arm64-v8a.apk`. An asset without an ABI suffix
  /// is treated as a universal build and used as the last resort.
  @visibleForTesting
  static Map<String, dynamic>? selectApkAsset(
    List<Map<String, dynamic>> assets,
    List<String> supportedAbis,
  ) {
    const knownAbis = ['arm64-v8a', 'armeabi-v7a', 'x86_64', 'x86'];

    final apks = assets.where((asset) {
      final name = (asset['name'] as String? ?? '').toLowerCase();
      return name.endsWith('.apk');
    }).toList();
    if (apks.isEmpty) return null;

    String nameOf(Map<String, dynamic> asset) =>
        (asset['name'] as String? ?? '').toLowerCase();

    for (final abi in supportedAbis) {
      final normalized = abi.toLowerCase();
      if (!knownAbis.contains(normalized)) continue;
      for (final apk in apks) {
        if (nameOf(apk).contains(normalized)) return apk;
      }
    }

    for (final abi in const ['arm64-v8a', 'armeabi-v7a']) {
      for (final apk in apks) {
        if (nameOf(apk).contains(abi)) return apk;
      }
    }

    for (final apk in apks) {
      if (!knownAbis.any(nameOf(apk).contains)) return apk;
    }

    return apks.first;
  }

  Future<File> download(
    UpdateInfo info,
    void Function(double progress) onProgress,
  ) async {
    final directory = await getTemporaryDirectory();
    final safeTag = info.tag.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final file = File('${directory.path}/area31-guestbook-$safeTag.apk');

    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(info.downloadUrl));
      final response = await client.send(request);
      if (response.statusCode != 200) {
        throw Exception('Download error ${response.statusCode}');
      }

      final total = response.contentLength ?? info.sizeBytes;
      final sink = file.openWrite();
      var received = 0;
      try {
        await for (final chunk in response.stream) {
          sink.add(chunk);
          received += chunk.length;
          if (total > 0) onProgress(received / total);
        }
      } finally {
        await sink.close();
      }
      return file;
    } finally {
      client.close();
    }
  }

  Future<bool> install(File file) async {
    if (!Platform.isAndroid) return false;

    final permission = await Permission.requestInstallPackages.request();
    if (!permission.isGranted) {
      await openAppSettings();
      return false;
    }

    final result = await OpenFilex.open(
      file.path,
      type: 'application/vnd.android.package-archive',
    );
    return result.type == ResultType.done;
  }
}
