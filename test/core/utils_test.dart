import 'package:blog_app/core/utils/format_date.dart';
import 'package:blog_app/core/utils/reading_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calculateReadingTime', () {
    test('short or empty text takes one minute', () {
      expect(calculateReadingTime(''), 1);
      expect(calculateReadingTime('Hello world'), 1);
    });

    test('rounds up at 200 words a minute', () {
      expect(calculateReadingTime(List.filled(200, 'word').join(' ')), 1);
      expect(calculateReadingTime(List.filled(201, 'word').join(' ')), 2);
      expect(calculateReadingTime(List.filled(1000, 'word').join('\n')), 5);
    });
  });

  test('formatDateDMY', () {
    expect(formatDateDMY(DateTime(2026, 12, 14)), '14 Dec 2026');
    expect(formatDateDMY(DateTime(2026, 1, 3)), '3 Jan 2026');
  });
}
