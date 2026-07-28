import 'package:flutter_test/flutter_test.dart';
import 'package:phsar_note/core/database/models/price_record.dart';

void main() {
  group('PriceRecord', () {
    test('normalizes an entered price to one base unit', () {
      final quantity = PriceRecord.normalizeQuantity(5, 'kg');
      final normalized = PriceRecord.normalizePrice(
        priceMinor: 21000,
        normalizedQuantity: quantity.value,
      );

      expect(normalized, 4200);
      expect(quantity.unitCode, 'kg');
    });

    test('calculates 7,000 KHR for 2 kg as 3,500 KHR/kg', () {
      final quantity = PriceRecord.normalizeQuantity(2, 'kg');

      expect(
        PriceRecord.normalizePrice(
          priceMinor: 7000,
          normalizedQuantity: quantity.value,
        ),
        3500,
      );
      expect(quantity.unitCode, 'kg');
    });

    test('calculates 1,200 KHR for 250 g as 4,800 KHR/kg', () {
      final quantity = PriceRecord.normalizeQuantity(250, 'g');

      expect(
        PriceRecord.normalizePrice(
          priceMinor: 1200,
          normalizedQuantity: quantity.value,
        ),
        4800,
      );
      expect(quantity.unitCode, 'kg');
    });

    test('round-trips through its database map', () {
      final recordedAt = DateTime.utc(2026, 7, 24, 8, 30);
      final record = PriceRecord(
        id: 'price-7',
        productId: 'product-2',
        marketId: 'market-3',
        priceMinor: 4200,
        currencyCode: 'khr',
        quantityValue: 1,
        unitCode: 'kg',
        normalizedQuantity: 1,
        normalizedPriceMinor: 4200,
        normalizedUnitCode: 'kg',
        recordedAt: recordedAt,
      );

      final restored = PriceRecord.fromMap(record.toMap());

      expect(restored.id, 'price-7');
      expect(restored.productId, 'product-2');
      expect(restored.marketId, 'market-3');
      expect(restored.currencyCode, 'KHR');
      expect(restored.normalizedPriceMinor, 4200);
      expect(restored.recordedAt, recordedAt);
    });
  });
}
