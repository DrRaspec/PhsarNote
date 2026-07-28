import 'package:flutter_test/flutter_test.dart';
import 'package:phsar_note/features/settings/domain/price_freshness.dart';

void main() {
  group('isPriceOutdated', () {
    final now = DateTime(2026, 7, 28, 18);

    test('becomes outdated on the configured day boundary', () {
      expect(
        isPriceOutdated(DateTime(2026, 7, 21, 23), freshnessDays: 7, now: now),
        isTrue,
      );
    });

    test('stays fresh before the configured period', () {
      expect(
        isPriceOutdated(DateTime(2026, 7, 22), freshnessDays: 7, now: now),
        isFalse,
      );
    });

    test('a missing price is not outdated', () {
      expect(isPriceOutdated(null, freshnessDays: 7, now: now), isFalse);
    });
  });
}
