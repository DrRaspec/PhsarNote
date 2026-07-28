import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phsar_note/core/database/models/category.dart';
import 'package:phsar_note/core/database/models/products.dart';
import 'package:phsar_note/core/widgets/app_snackbar.dart';
import 'package:phsar_note/features/products/domain/repositories/product_repository.dart';

class AddProductController extends GetxController {
  AddProductController(this._repository);

  final ProductRepository _repository;

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final noteController = TextEditingController();
  final categories = <Category>[].obs;
  final selectedCategoryId = RxnString();
  final selectedUnit = productUnits.first.obs;
  final selectedIconKey = 'generic_product'.obs;
  final isFavorite = false.obs;
  final isLoading = true.obs;
  final isSaving = false.obs;
  Product? _editingProduct;

  String? get productId {
    final arguments = Get.arguments;
    if (arguments is String) return arguments;
    if (arguments is Map) return arguments['productId'] as String?;
    return null;
  }

  bool get isEditing => productId != null;
  String get pageTitle => isEditing ? 'Edit product' : 'Add product';
  String get saveLabel => isEditing ? 'Save changes' : 'Save product';

  static const productUnits = [
    ProductUnit(code: 'kg', label: 'Kilogram (kg)'),
    ProductUnit(code: 'g', label: 'Gram (g)'),
    ProductUnit(code: 'l', label: 'Liter (L)'),
    ProductUnit(code: 'ml', label: 'Milliliter (ml)'),
    ProductUnit(code: 'item', label: 'Piece (pc)'),
    ProductUnit(code: 'bottle', label: 'Bottle'),
    ProductUnit(code: 'dozen', label: 'Dozen'),
    ProductUnit(code: 'pack', label: 'Pack'),
  ];

  static const productIcons = [
    'generic_product',
    'jasmine_rice',
    'noodles',
    'chicken',
    'pork_belly',
    'beef',
    'fish',
    'farm_eggs',
    'tomatoes',
    'apple',
    'milk',
    'bread',
    'cooking_oil',
    'beverage',
    'sugar',
  ];

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      final id = productId;
      final results = await Future.wait([
        _repository.getCategories(),
        if (id != null) _repository.getProductById(id),
      ]);
      categories.assignAll(results[0] as List<Category>);
      _editingProduct = id == null ? null : results[1] as Product?;
      final product = _editingProduct;
      if (product != null) {
        nameController.text = product.name;
        noteController.text = product.note ?? '';
        selectedCategoryId.value = product.categoryId;
        selectedIconKey.value = product.iconKey ?? 'generic_product';
        isFavorite.value = product.isFavorite;
        selectedUnit.value =
            productUnits.firstWhereOrNull(
              (unit) => unit.code == product.defaultUnitCode,
            ) ??
            productUnits.first;
      } else if (categories.isNotEmpty) {
        selectedCategoryId.value = categories.first.id;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> save() async {
    if (isSaving.value || !(formKey.currentState?.validate() ?? false)) return;
    isSaving.value = true;
    try {
      final unit = selectedUnit.value;
      final original = _editingProduct;
      final editing = original != null;
      final updated = Product(
        id: original?.id,
        categoryId: selectedCategoryId.value,
        name: nameController.text,
        defaultUnitCode: unit.code,
        iconKey: selectedIconKey.value,
        imagePath: original?.imagePath,
        note: noteController.text,
        isFavorite: isFavorite.value,
        favoriteSortOrder: original?.favoriteSortOrder,
        isArchived: original?.isArchived ?? false,
        createdAt: original?.createdAt,
        updatedAt: DateTime.now(),
      );
      final id = original == null
          ? await _repository.insertProduct(updated)
          : original.id!;
      if (original != null) {
        await _repository.updateProduct(updated);
      }
      if (original == null && updated.isFavorite) {
        await _repository.setFavorite(id, favorite: true);
      } else if (original != null &&
          original.isFavorite != updated.isFavorite) {
        await _repository.setFavorite(id, favorite: updated.isFavorite);
      }
      Get.back(result: id);
      AppSnackbar.success(
        title: editing ? 'Product updated' : 'Product saved',
        message: editing
            ? 'Product updated successfully.'
            : 'The product was added successfully.',
      );
    } finally {
      isSaving.value = false;
    }
  }

  String? validateName(String? value) =>
      value == null || value.trim().isEmpty ? 'Enter a product name' : null;

  @override
  void onClose() {
    nameController.dispose();
    noteController.dispose();
    super.onClose();
  }
}

class ProductUnit {
  const ProductUnit({required this.code, required this.label});

  final String code;
  final String label;
}
