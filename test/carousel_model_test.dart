import 'package:flutter_test/flutter_test.dart';
import 'package:guestbook/app/carousel/carousel_model.dart';

void main() {
  test('parses valid carousel results and preserves order', () {
    final items = CarouselParser.parseResults({
      'count': 2,
      'results': [
        {
          'id': 2,
          'title': 'Second',
          'subtitle': 'Sub 2',
          'media_type': 'video',
          'media_url': 'https://example.com/video.mp4',
          'updated_at': '2026-12-08T10:30:00',
        },
        {
          'id': 1,
          'title': 'First',
          'media_type': 'image',
          'media_url': 'https://example.com/image.jpg',
          'updated_at': '2026-12-08T09:00:00',
        },
      ],
    });

    expect(items.map((item) => item.id), [2, 1]);
    expect(items.first.mediaType, CarouselMediaType.video);
    expect(items.first.subtitle, 'Sub 2');
    expect(items.last.subtitle, isNull);
    expect(items.map((item) => item.sortOrder), [0, 1]);
  });

  test('skips items with missing or unsupported fields', () {
    final items = CarouselParser.parseResults({
      'results': [
        {
          'id': 1,
          'title': 'Invalid type',
          'media_type': 'audio',
          'media_url': 'https://example.com/a.mp3',
          'updated_at': '2026-12-08T10:30:00',
        },
        {
          'title': 'Missing id',
          'media_type': 'image',
          'media_url': 'https://example.com/a.jpg',
          'updated_at': '2026-12-08T10:30:00',
        },
        {
          'id': 2,
          'title': 'Valid',
          'media_type': 'image',
          'media_url': 'https://example.com/a.jpg',
          'updated_at': '2026-12-08T10:30:00',
        },
      ],
    });

    expect(items.map((item) => item.id), [2]);
  });

  test('throws when results is not a list', () {
    expect(
      () => CarouselParser.parseResults({'count': 0}),
      throwsFormatException,
    );
  });
}
