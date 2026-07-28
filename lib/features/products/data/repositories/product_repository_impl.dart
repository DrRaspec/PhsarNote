import 'package:phsar_note/core/database/dao/category_dao.dart';
import 'package:phsar_note/core/database/dao/product_dao.dart';
import 'package:phsar_note/core/database/models/category.dart';
import 'package:phsar_note/core/database/models/products.dart';
import 'package:phsar_note/features/products/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._productDao, this._categoryDao);

  final ProductDao _productDao;
  final CategoryDao _categoryDao;

  @override
  Future<List<Product>> getProducts({
    String? search,
    String? categoryId,
    bool favoritesOnly = false,
    bool includeArchived = false,
    int? limit,
    int? offset,
  }) {
    return _productDao.getProducts(
      search: search,
      categoryId: categoryId,
      favoritesOnly: favoritesOnly,
      includeArchived: includeArchived,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<Product?> getProductById(String id) => _productDao.getProductById(id);

  @override
  Future<String> insertProduct(Product product) =>
      _productDao.insertProduct(product);

  @override
  Future<bool> updateProduct(Product product) =>
      _productDao.updateProduct(product);

  @override
  Future<bool> setFavorite(String id, {required bool favorite}) =>
      _productDao.setFavorite(id, favorite: favorite);

  @override
  Future<void> reorderFavorites(List<String> orderedIds) =>
      _productDao.reorderFavorites(orderedIds);

  @override
  Future<bool> archiveProduct(String id, {bool archived = true}) =>
      _productDao.archiveProduct(id, archived: archived);

  @override
  Future<List<Category>> getCategories({bool includeArchived = false}) =>
      _categoryDao.getCategories(includeArchived: includeArchived);
}
