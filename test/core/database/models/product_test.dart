import 'package:flutter_test/flutter_test.dart';
import 'package:phsar_note/core/database/models/products.dart';

void main() {
  test('Product preserves persisted favorite order', () {
    final timestamp = DateTime(2026, 7, 25);
    final product = Product(
      id: 'product-1',
      name: 'Jasmine rice',
      defaultUnitCode: 'kg',
      isFavorite: true,
      favoriteSortOrder: 2,
      createdAt: timestamp,
      updatedAt: timestamp,
    );

    final restored = Product.fromMap(product.toMap());

    expect(restored.isFavorite, isTrue);
    expect(restored.favoriteSortOrder, 2);
  });
}
