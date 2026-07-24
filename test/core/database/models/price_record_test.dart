import 'package:flutter_test/flutter_test.dart';
import 'package:phsar_note/core/database/models/price_record.dart';

void main() {
  group('PriceRecord', () {
    test('normalizes an entered price to the product default quantity', () {
      final normalized = PriceRecord.normalizePrice(
        priceMinor: 21000,
        enteredQuantity: 5,
        productDefaultQuantity: 1,
      );

      expect(normalized, 4200);
    });

    test('round-trips through its database map', () {
      final recordedAt = DateTime.utc(2026, 7, 24, 8, 30);
      final record = PriceRecord(
        id: 7,
        productId: 2,
        marketId: 3,
        priceMinor: 4200,
        currencyCode: 'khr',
        quantity: 1,
        unitCode: 'kg',
        normalizedPriceMinor: 4200,
        normalizedUnitCode: 'kg',
        recordedAt: recordedAt,
      );

      final restored = PriceRecord.fromMap(record.toMap());

      expect(restored.id, 7);
      expect(restored.productId, 2);
      expect(restored.marketId, 3);
      expect(restored.currencyCode, 'KHR');
      expect(restored.normalizedPriceMinor, 4200);
      expect(restored.recordedAt, recordedAt);
    });
  });
}
