import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phsar_note/core/database/models/app_settings.dart';
import 'package:phsar_note/core/database/models/market.dart';
import 'package:phsar_note/core/database/models/price_record.dart';
import 'package:phsar_note/core/database/models/products.dart';
import 'package:phsar_note/core/services/local_photo_service.dart';
import 'package:phsar_note/core/widgets/app_snackbar.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/features/markets/domain/repositories/market_repository.dart';
import 'package:phsar_note/features/prices/domain/repositories/price_repository.dart';
import 'package:phsar_note/features/products/domain/repositories/product_repository.dart';
import 'package:phsar_note/features/settings/domain/repositories/app_setting_repository.dart';

class AddPriceController extends GetxController {
  AddPriceController(
    this._productRepository,
    this._marketRepository,
    this._priceRepository,
    this._settingsRepository,
    this._photoService,
  );

  final ProductRepository _productRepository;
  final MarketRepository _marketRepository;
  final PriceRepository _priceRepository;
  final AppSettingsRepository _settingsRepository;
  final LocalPhotoService _photoService;

  final formKey = GlobalKey<FormState>();
  final priceController = TextEditingController();
  final quantityController = TextEditingController(text: '1');
  final sellerController = TextEditingController();
  final noteController = TextEditingController();

  final products = <Product>[].obs;
  final markets = <Market>[].obs;
  final selectedProductId = RxnString();
  final selectedMarketId = RxnString();
  final selectedUnitCode = RxnString();
  final selectedDate = DateTime.now().obs;
  final currencyCode = 'USD'.obs;
  final showMoreDetails = true.obs;
  final inputRevision = 0.obs;
  final photoPreviewPath = RxnString();
  final isLoading = true.obs;
  final isSaving = false.obs;

  Product? get selectedProduct =>
      products.firstWhereOrNull((item) => item.id == selectedProductId.value);

  Market? get selectedMarket =>
      markets.firstWhereOrNull((item) => item.id == selectedMarketId.value);

  String get selectedUnitLabel {
    final code = selectedUnitCode.value;
    return units.firstWhereOrNull((unit) => unit.code == code)?.label ??
        (code?.toUpperCase() ?? 'Unit');
  }

  List<PriceUnit> get compatibleUnits {
    final family = _unitFamily(selectedProduct?.defaultUnitCode);
    final matches = units.where((unit) => unit.family == family).toList();
    if (matches.isNotEmpty) return matches;
    final code = _canonicalUnit(selectedProduct?.defaultUnitCode);
    return code == null
        ? const []
        : [PriceUnit(code: code, label: code.toUpperCase(), family: 'custom')];
  }

  String? get normalizedSummary {
    inputRevision.value;
    final price = double.tryParse(
      priceController.text.replaceAll(',', '').trim(),
    );
    final quantity = double.tryParse(quantityController.text.trim());
    final unit = selectedUnitCode.value;
    if (price == null ||
        price <= 0 ||
        quantity == null ||
        quantity <= 0 ||
        unit == null) {
      return null;
    }

    final minor = currencyCode.value.toUpperCase() == 'USD'
        ? (price * 100).round()
        : price.round();
    final normalized = PriceRecord.normalizeQuantity(quantity, unit);
    final normalizedPrice = PriceRecord.normalizePrice(
      priceMinor: minor,
      normalizedQuantity: normalized.value,
    );
    final amount = currencyCode.value.toUpperCase() == 'USD'
        ? (normalizedPrice / 100).toStringAsFixed(2)
        : _withThousands(normalizedPrice);
    return 'Equivalent to $amount ${currencyCode.value.toUpperCase()}'
        '/${normalized.unitCode}';
  }

  static const units = [
    PriceUnit(code: 'kg', label: 'Kilogram (kg)', family: 'mass'),
    PriceUnit(code: 'g', label: 'Gram (g)', family: 'mass'),
    PriceUnit(code: 'l', label: 'Liter (L)', family: 'volume'),
    PriceUnit(code: 'ml', label: 'Milliliter (ml)', family: 'volume'),
    PriceUnit(code: 'item', label: 'Piece (pc)', family: 'count'),
    PriceUnit(code: 'dozen', label: 'Dozen', family: 'count'),
    PriceUnit(code: 'bottle', label: 'Bottle', family: 'bottle'),
    PriceUnit(code: 'pack', label: 'Pack', family: 'pack'),
  ];

  @override
  void onInit() {
    super.onInit();
    priceController.addListener(_notifyInputChanged);
    quantityController.addListener(_notifyInputChanged);
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _productRepository.getProducts(),
        _marketRepository.getMarkets(),
        _settingsRepository.getSettings(),
      ]);
      products.assignAll(results[0] as List<Product>);
      markets.assignAll(results[1] as List<Market>);
      currencyCode.value = (results[2] as AppSettings).defaultCurrencyCode;

      final requestedProductId = _requestedProductId;
      final requestedProductExists = products.any(
        (product) => product.id == requestedProductId,
      );
      if (requestedProductExists) {
        selectProduct(requestedProductId);
      } else if (products.isNotEmpty) {
        selectProduct(products.first.id);
      }
      final requestedMarketId = _requestedMarketId;
      if (markets.any((market) => market.id == requestedMarketId)) {
        selectedMarketId.value = requestedMarketId;
      } else if (markets.isNotEmpty) {
        selectedMarketId.value = markets.first.id;
      }
    } finally {
      isLoading.value = false;
    }
  }

  void selectProduct(String? id) {
    selectedProductId.value = id;
    quantityController.text = '1';
    final defaultUnit = _canonicalUnit(selectedProduct?.defaultUnitCode);
    selectedUnitCode.value =
        compatibleUnits.any((unit) => unit.code == defaultUnit)
        ? defaultUnit
        : compatibleUnits.firstOrNull?.code;
    _notifyInputChanged();
  }

  void selectUnit(String? code) {
    final canonical = _canonicalUnit(code);
    if (canonical == null ||
        !compatibleUnits.any((unit) => unit.code == canonical)) {
      return;
    }
    selectedUnitCode.value = canonical;
    _notifyInputChanged();
  }

  Future<void> addProduct() async {
    final id = await Get.toNamed(AppRoutes.addProduct);
    if (id is! String) return;
    products.assignAll(await _productRepository.getProducts());
    selectProduct(id);
  }

  Future<void> addMarket({required String name, String? address}) async {
    final id = await _marketRepository.insertMarket(
      Market(name: name, address: address),
    );
    markets.assignAll(await _marketRepository.getMarkets());
    selectedMarketId.value = id;
  }

  Future<void> pickPhoto(LocalPhotoSource source) async {
    try {
      final path = await _photoService.pick(source);
      if (path != null) photoPreviewPath.value = path;
    } catch (_) {
      AppSnackbar.info(
        title: 'Photo unavailable',
        message: 'Camera or photo-library access was not granted.',
      );
    }
  }

  void removePhoto() => photoPreviewPath.value = null;

  Future<void> chooseDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) selectedDate.value = picked;
  }

  Future<void> save() async {
    if (isSaving.value || !(formKey.currentState?.validate() ?? false)) return;
    final product = selectedProduct;
    final productId = product?.id;
    final marketId = selectedMarketId.value;
    final unitCode = selectedUnitCode.value;
    if (product == null ||
        productId == null ||
        marketId == null ||
        unitCode == null) {
      return;
    }
    if (!compatibleUnits.any((unit) => unit.code == unitCode)) {
      AppSnackbar.info(
        title: 'Select a valid unit',
        message: 'Choose a unit compatible with ${product.name}.',
      );
      return;
    }
    final today = DateTime.now();
    final observationDate = selectedDate.value;
    final selectedDay = DateTime(
      observationDate.year,
      observationDate.month,
      observationDate.day,
    );
    final currentDay = DateTime(today.year, today.month, today.day);
    if (selectedDay.isAfter(currentDay)) {
      AppSnackbar.info(
        title: 'Invalid observation date',
        message: 'The observation date cannot be in the future.',
      );
      return;
    }

    final enteredPrice = double.parse(
      priceController.text.replaceAll(',', '').trim(),
    );
    final quantity = double.parse(quantityController.text.trim());
    final priceMinor = currencyCode.value.toUpperCase() == 'USD'
        ? (enteredPrice * 100).round()
        : enteredPrice.round();

    isSaving.value = true;
    try {
      final now = DateTime.now();
      final date = selectedDate.value;
      final recordedAt = DateTime(
        date.year,
        date.month,
        date.day,
        now.hour,
        now.minute,
        now.second,
      );
      final normalized = PriceRecord.normalizeQuantity(quantity, unitCode);
      final previewPath = photoPreviewPath.value;
      final photoPath = previewPath == null
          ? null
          : await _photoService.persist(previewPath);
      await _priceRepository.insertPriceRecord(
        PriceRecord(
          productId: productId,
          marketId: marketId,
          priceMinor: priceMinor,
          currencyCode: currencyCode.value,
          quantityValue: quantity,
          unitCode: unitCode,
          normalizedQuantity: normalized.value,
          normalizedPriceMinor: PriceRecord.normalizePrice(
            priceMinor: priceMinor,
            normalizedQuantity: normalized.value,
          ),
          normalizedUnitCode: normalized.unitCode,
          sellerName: sellerController.text,
          note: noteController.text,
          photoPath: photoPath,
          recordedAt: recordedAt,
        ),
      );
      Get.back(result: true);
      AppSnackbar.success(
        title: 'Price saved',
        message: 'Price saved successfully.',
      );
    } catch (_) {
      AppSnackbar.info(
        title: 'Price not saved',
        message: 'Please check the details and try again.',
      );
    } finally {
      isSaving.value = false;
    }
  }

  String? requiredSelection(String? value, String message) =>
      value == null ? message : null;

  String? validatePrice(String? value) {
    final error = _positiveNumber(value);
    if (error != null) return error;
    final entered = double.parse(value!.replaceAll(',', '').trim());
    final minor = currencyCode.value.toUpperCase() == 'USD'
        ? (entered * 100).round()
        : entered.round();
    return minor < 1 ? 'Enter at least one currency unit' : null;
  }

  String? validateQuantity(String? value) {
    final error = _positiveNumber(value);
    if (error != null) return error;
    final unit = selectedUnitCode.value;
    if (unit == null) return 'Select a unit';
    if (!compatibleUnits.any((item) => item.code == unit)) {
      return 'Select a compatible unit';
    }
    return null;
  }

  String? _positiveNumber(String? value) {
    final number = double.tryParse((value ?? '').replaceAll(',', '').trim());
    return number == null || number <= 0
        ? 'Enter a value greater than 0'
        : null;
  }

  String? get _requestedProductId {
    final arguments = Get.arguments;
    if (arguments is String) return arguments;
    if (arguments is Map) return arguments['productId'] as String?;
    return null;
  }

  String? get _requestedMarketId {
    final arguments = Get.arguments;
    if (arguments is Map) return arguments['marketId'] as String?;
    return null;
  }

  void _notifyInputChanged() => inputRevision.value++;

  @override
  void onClose() {
    priceController.removeListener(_notifyInputChanged);
    quantityController.removeListener(_notifyInputChanged);
    priceController.dispose();
    quantityController.dispose();
    sellerController.dispose();
    noteController.dispose();
    super.onClose();
  }
}

class PriceUnit {
  const PriceUnit({
    required this.code,
    required this.label,
    required this.family,
  });

  final String code;
  final String label;
  final String family;
}

String? _canonicalUnit(String? code) {
  return switch (code?.trim().toLowerCase()) {
    'pc' || 'piece' || 'pieces' => 'item',
    'liter' || 'litre' => 'l',
    final value => value,
  };
}

String _unitFamily(String? code) {
  return switch (_canonicalUnit(code)) {
    'kg' || 'g' => 'mass',
    'l' || 'ml' => 'volume',
    'item' || 'dozen' => 'count',
    'bottle' => 'bottle',
    'pack' => 'pack',
    _ => 'custom',
  };
}

String _withThousands(int value) => value.toString().replaceAllMapped(
  RegExp(r'(?<=\d)(?=(\d{3})+(?!\d))'),
  (_) => ',',
);
