import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/core/utils/formatters.dart';
import 'package:news_app/data/models/news_source.dart';

void main() {
  group('formatters', () {
    final now = DateTime(2026, 12, 9, 12);

    test('timeAgo', () {
      expect(timeAgo(now.subtract(const Duration(minutes: 46)), now: now),
          '46 min ago');
      expect(timeAgo(now.subtract(const Duration(hours: 2)), now: now), '2h ago');
      expect(timeAgo(null), '');
    });

    test('email validation', () {
      expect(validateEmail(''), isNotNull);
      expect(validateEmail('alex@'), isNotNull);
      expect(validateEmail('alex@example.com'), isNull);
    });

    test('password validation', () {
      expect(validatePassword('short'), isNotNull);
      expect(validatePassword('longenough'), isNull);
    });

    test('hostOf strips www', () {
      expect(hostOf('https://www.dailyledger.com/a/b'), 'dailyledger.com');
    });
  });

  test('source monogram initials', () {
    expect(const NewsSource(id: 'a', name: 'Daily Ledger').initials, 'DL');
    expect(const NewsSource(id: 'b', name: 'Northline').initials, 'NO');
    expect(const NewsSource(id: 'c', name: 'The Meridian').initials, 'TM');
  });
}
