import 'package:phsar_note/core/database/models/category.dart';
import 'package:phsar_note/core/database/models/products.dart';

abstract interface class ProductRepository {
  Future<List<Product>> getProducts({
    String? search,
    String? categoryId,
    bool favoritesOnly = false,
    bool includeArchived = false,
    int? limit,
    int? offset,
  });

  Future<Product?> getProductById(String id);
  Future<String> insertProduct(Product product);
  Future<bool> updateProduct(Product product);
  Future<bool> setFavorite(String id, {required bool favorite});
  Future<void> reorderFavorites(List<String> orderedIds);
  Future<bool> archiveProduct(String id, {bool archived = true});
  Future<List<Category>> getCategories({bool includeArchived = false});
}
