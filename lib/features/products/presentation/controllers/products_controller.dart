import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/category_localization.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/core/database/models/category.dart';
import 'package:phsar_note/core/database/models/price_record.dart';
import 'package:phsar_note/core/database/models/products.dart';
import 'package:phsar_note/features/prices/domain/repositories/price_repository.dart';
import 'package:phsar_note/features/products/domain/repositories/product_repository.dart';

class ProductsController extends GetxController {
  ProductsController(this._productRepository, this._priceRepository);

  final ProductRepository _productRepository;
  final PriceRepository _priceRepository;
  final products = <Product>[].obs;
  final categories = <Category>[].obs;
  final latestPrices = <String, PriceRecord>{}.obs;
  final isLoading = true.obs;
  final errorMessage = RxnString();
  final selectedCategoryId = RxnString();
  final searchQuery = ''.obs;
  final showCategoryFilters = false.obs;
  final favoritesOnly = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;
  final scrollController = ScrollController();

  Timer? _searchDebounce;
  int _queryVersion = 0;
  static const _pageSize = 20;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    load();
  }

  Future<void> load({bool showLoading = true}) async {
    final queryVersion = ++_queryVersion;
    isLoadingMore.value = false;
    if (showLoading) isLoading.value = true;
    errorMessage.value = null;
    try {
      final results = await Future.wait([
        _productRepository.getProducts(
          search: searchQuery.value,
          categoryId: selectedCategoryId.value,
          favoritesOnly: favoritesOnly.value,
          limit: _pageSize,
          offset: 0,
        ),
        _productRepository.getCategories(),
        _priceRepository.getRecentRecords(),
      ]);
      if (queryVersion != _queryVersion) return;
      final firstPage = results[0] as List<Product>;
      products.assignAll(firstPage);
      hasMore.value = firstPage.length == _pageSize;
      categories.assignAll(results[1] as List<Category>);

      final prices = <String, PriceRecord>{};
      for (final record in results[2] as List<PriceRecord>) {
        prices.putIfAbsent(record.productId, () => record);
      }
      latestPrices.assignAll(prices);
    } catch (error) {
      if (queryVersion == _queryVersion) {
        errorMessage.value = error.toString();
      }
    } finally {
      if (queryVersion == _queryVersion) {
        isLoading.value = false;
      }
    }
  }

  void search(String value) {
    searchQuery.value = value.trim();
    _searchDebounce?.cancel();
    _searchDebounce = Timer(
      const Duration(milliseconds: 300),
      () => load(showLoading: false),
    );
  }

  Future<void> selectCategory(String? categoryId) async {
    if (selectedCategoryId.value == categoryId && !favoritesOnly.value) return;
    favoritesOnly.value = false;
    selectedCategoryId.value = categoryId;
    await load(showLoading: false);
  }

  Future<void> selectFavorites() async {
    if (favoritesOnly.value) return;
    favoritesOnly.value = true;
    selectedCategoryId.value = null;
    await load(showLoading: false);
  }

  void toggleCategoryFilters() => showCategoryFilters.toggle();

  Future<void> loadMore() async {
    if (isLoading.value ||
        isLoadingMore.value ||
        !hasMore.value ||
        errorMessage.value != null) {
      return;
    }

    isLoadingMore.value = true;
    final queryVersion = _queryVersion;
    try {
      final nextPage = await _productRepository.getProducts(
        search: searchQuery.value,
        categoryId: selectedCategoryId.value,
        favoritesOnly: favoritesOnly.value,
        limit: _pageSize,
        offset: products.length,
      );
      if (queryVersion != _queryVersion) return;
      products.addAll(nextPage);
      hasMore.value = nextPage.length == _pageSize;
    } catch (_) {
      hasMore.value = false;
    } finally {
      isLoadingMore.value = false;
    }
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    if (scrollController.position.extentAfter < 240) {
      loadMore();
    }
  }

  Future<void> toggleFavorite(Product product) async {
    final id = product.id;
    if (id == null) return;
    await _productRepository.setFavorite(id, favorite: !product.isFavorite);
    await load(showLoading: false);
  }

  String categoryName(Product product) {
    return categories
            .firstWhereOrNull((category) => category.id == product.categoryId)
            ?.localizedName ??
        LocaleKeys.others.tr;
  }

  Category? categoryFor(Product product) => categories.firstWhereOrNull(
    (category) => category.id == product.categoryId,
  );

  PriceRecord? latestPriceFor(Product product) => latestPrices[product.id];

  Future<void> addProduct() async {
    final result = await Get.toNamed(AppRoutes.addProduct);
    if (result is String) await load(showLoading: false);
  }

  Future<void> openDetails(Product product) async {
    if (product.id == null) return;
    await Get.toNamed(AppRoutes.productDetails, arguments: product.id);
    await load(showLoading: false);
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.onClose();
  }
}
