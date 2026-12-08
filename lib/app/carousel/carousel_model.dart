enum CarouselMediaType { image, video }

CarouselMediaType? parseCarouselMediaType(String? value) {
  switch (value?.toLowerCase()) {
    case 'image':
      return CarouselMediaType.image;
    case 'video':
      return CarouselMediaType.video;
    default:
      return null;
  }
}

class CarouselRemoteItem {
  const CarouselRemoteItem({
    required this.id,
    required this.title,
    required this.mediaType,
    required this.mediaUrl,
    required this.updatedAt,
    required this.sortOrder,
    this.subtitle,
  });

  final int id;
  final String title;
  final String? subtitle;
  final CarouselMediaType mediaType;
  final String mediaUrl;
  final String updatedAt;
  final int sortOrder;
}

class CarouselItem {
  const CarouselItem({
    required this.id,
    required this.title,
    required this.mediaType,
    required this.localPath,
    required this.updatedAt,
    required this.sortOrder,
    this.subtitle,
  });

  final int id;
  final String title;
  final String? subtitle;
  final CarouselMediaType mediaType;
  final String localPath;
  final String updatedAt;
  final int sortOrder;

  CarouselItem copyWith({
    String? title,
    String? subtitle,
    int? sortOrder,
    String? localPath,
    String? updatedAt,
  }) {
    return CarouselItem(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      mediaType: mediaType,
      localPath: localPath ?? this.localPath,
      updatedAt: updatedAt ?? this.updatedAt,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'remote_id': id,
      'title': title,
      'subtitle': subtitle,
      'media_type': mediaType.name,
      'local_path': localPath,
      'updated_at': updatedAt,
      'sort_order': sortOrder,
      'synced_at': DateTime.now().toIso8601String(),
    };
  }

  static CarouselItem fromMap(Map<String, Object?> map) {
    final mediaType = parseCarouselMediaType(map['media_type'] as String?);
    if (mediaType == null) {
      throw const FormatException('Invalid local carousel media type');
    }
    return CarouselItem(
      id: map['remote_id'] as int,
      title: map['title'] as String,
      subtitle: map['subtitle'] as String?,
      mediaType: mediaType,
      localPath: map['local_path'] as String,
      updatedAt: map['updated_at'] as String,
      sortOrder: map['sort_order'] as int,
    );
  }
}

class CarouselParser {
  const CarouselParser._();

  static List<CarouselRemoteItem> parseResults(Map<String, dynamic> json) {
    final rawResults = json['results'];
    if (rawResults is! List) {
      throw const FormatException('Carousel response has no results list');
    }

    final items = <CarouselRemoteItem>[];
    for (var index = 0; index < rawResults.length; index++) {
      final raw = rawResults[index];
      if (raw is! Map) continue;

      final id = _asInt(raw['id']);
      final title = _asString(raw['title']);
      final mediaType = parseCarouselMediaType(_asString(raw['media_type']));
      final mediaUrl = _asString(raw['media_url']);
      final updatedAt = _asString(raw['updated_at']);

      if (id == null ||
          title == null ||
          title.isEmpty ||
          mediaType == null ||
          mediaUrl == null ||
          mediaUrl.isEmpty ||
          updatedAt == null ||
          updatedAt.isEmpty) {
        continue;
      }

      items.add(
        CarouselRemoteItem(
          id: id,
          title: title,
          subtitle: _asString(raw['subtitle']),
          mediaType: mediaType,
          mediaUrl: mediaUrl,
          updatedAt: updatedAt,
          sortOrder: index,
        ),
      );
    }
    return items;
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('$value');
  }

  static String? _asString(Object? value) {
    if (value == null) return null;
    return value.toString();
  }
}
