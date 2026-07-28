import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:phsar_note/core/database/models/market.dart';
import 'package:phsar_note/core/database/models/products.dart';
import 'package:phsar_note/core/services/local_photo_service.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_product_icon.dart';
import 'package:phsar_note/features/prices/presentation/controllers/add_price_controller.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class AddPricePage extends GetView<AddPriceController> {
  const AddPricePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: Get.back,
          icon: const Icon(Icons.chevron_left_rounded, size: 32),
          color: Theme.of(context).colorScheme.primary,
        ),
        title: const Text('Add price'),
        centerTitle: true,
      ),
      body: Obx(
        () => controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: controller.formKey,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    12,
                    20,
                    24 + MediaQuery.viewPaddingOf(context).bottom,
                  ),
                  children: [
                    _ProductField(
                      controller: controller,
                      onTap: () => _showProductPicker(context),
                    ),
                    const SizedBox(height: 18),
                    _MarketField(
                      controller: controller,
                      onTap: () => _showMarketPicker(context),
                    ),
                    const SizedBox(height: 18),
                    const _FieldLabel(text: 'Price'),
                    const SizedBox(height: 7),
                    TextFormField(
                      controller: controller.priceController,
                      validator: controller.validatePrice,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
                      ],
                      style: Theme.of(context).textTheme.titleLarge,
                      decoration: InputDecoration(
                        hintText: '0',
                        suffixIcon: _SuffixBox(
                          width: 92,
                          child: AppText(
                            text: controller.currencyCode.value,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        suffixIconConstraints: const BoxConstraints(
                          minWidth: 92,
                          minHeight: 52,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const _FieldLabel(text: 'Quantity'),
                    const SizedBox(height: 7),
                    TextFormField(
                      controller: controller.quantityController,
                      validator: controller.validateQuantity,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      style: Theme.of(context).textTheme.titleLarge,
                      decoration: InputDecoration(
                        suffixIcon: _UnitSuffix(controller: controller),
                        suffixIconConstraints: const BoxConstraints(
                          minWidth: 180,
                          minHeight: 52,
                        ),
                      ),
                    ),
                    if (controller.normalizedSummary case final summary?) ...[
                      const SizedBox(height: 6),
                      AppText(
                        text: summary,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    const _FieldLabel(text: 'Date'),
                    const SizedBox(height: 7),
                    InkWell(
                      onTap: () => controller.chooseDate(context),
                      borderRadius: BorderRadius.circular(12),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          prefixIcon: Padding(
                            padding: const EdgeInsets.all(14),
                            child: SvgPicture.asset(
                              Assets.icons.actions.calendar.path,
                              width: 22,
                              height: 22,
                            ),
                          ),
                          suffixIcon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                          ),
                        ),
                        child: AppText(
                          text: _formatDate(controller.selectedDate.value),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    InkWell(
                      onTap: () => controller.showMoreDetails.toggle(),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            AppText(
                              text: 'More details',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const Spacer(),
                            Icon(
                              controller.showMoreDetails.value
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (controller.showMoreDetails.value) ...[
                      const SizedBox(height: 12),
                      const _FieldLabel(text: 'Seller / stall name'),
                      const SizedBox(height: 7),
                      TextFormField(
                        controller: controller.sellerController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          hintText: 'Optional seller name',
                        ),
                      ),
                      const SizedBox(height: 16),
                      const _FieldLabel(text: 'Note (optional)'),
                      const SizedBox(height: 7),
                      TextFormField(
                        controller: controller.noteController,
                        minLines: 2,
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Brand, quality, promotion, or condition',
                        ),
                      ),
                      const SizedBox(height: 16),
                      const _FieldLabel(text: 'Local photo (optional)'),
                      const SizedBox(height: 7),
                      _PhotoButton(
                        photoPath: controller.photoPreviewPath.value,
                        onTap: () => _showPhotoOptions(context),
                        onRemove: controller.removePhoto,
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: controller.isSaving.value
                          ? null
                          : controller.save,
                      child: controller.isSaving.value
                          ? SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            )
                          : AppText(
                              text: 'Save price',
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          Assets.icons.data.shieldDevice.path,
                          width: 17,
                          height: 17,
                        ),
                        const SizedBox(width: 6),
                        AppText(
                          text: 'Stored only on this device.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Future<void> _showProductPicker(BuildContext context) async {
    final result = await _showSearchablePicker<Product>(
      context,
      title: 'Choose product',
      searchHint: 'Search products',
      items: controller.products,
      matches: (product, query) =>
          product.name.toLowerCase().contains(query.toLowerCase()),
      titleFor: (product) => product.name,
      leadingFor: (product) =>
          HomeProductIcon(iconKey: product.iconKey, size: 38),
      addLabel: 'Add new product',
    );
    if (result case _PickerSelection<Product>(:final item)) {
      controller.selectProduct(item.id);
    } else if (result is _AddPickerItem) {
      await controller.addProduct();
    }
  }

  Future<void> _showMarketPicker(BuildContext context) async {
    final result = await _showSearchablePicker<Market>(
      context,
      title: 'Choose market',
      searchHint: 'Search markets',
      items: controller.markets,
      matches: (market, query) =>
          market.name.toLowerCase().contains(query.toLowerCase()) ||
          (market.address?.toLowerCase().contains(query.toLowerCase()) ??
              false),
      titleFor: (market) => market.name,
      subtitleFor: (market) => market.address,
      leadingFor: (_) => CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: SvgPicture.asset(
          Assets.icons.data.storefront.path,
          width: 21,
          colorFilter: ColorFilter.mode(
            Theme.of(context).colorScheme.primary,
            BlendMode.srcIn,
          ),
        ),
      ),
      addLabel: 'Add new market',
    );
    if (result case _PickerSelection<Market>(:final item)) {
      controller.selectedMarketId.value = item.id;
    } else if (result is _AddPickerItem && context.mounted) {
      await _showAddMarketDialog(context);
    }
  }

  Future<void> _showAddMarketDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => _AddMarketDialog(controller: controller),
    );
  }

  Future<void> _showPhotoOptions(BuildContext context) async {
    final source = await showModalBottomSheet<LocalPhotoSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const AppText(text: 'Take a photo'),
                onTap: () => Navigator.pop(context, LocalPhotoSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const AppText(text: 'Choose from photo library'),
                onTap: () => Navigator.pop(context, LocalPhotoSource.gallery),
              ),
              if (controller.photoPreviewPath.value != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded),
                  title: const AppText(text: 'Remove photo'),
                  onTap: () {
                    controller.removePhoto();
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        ),
      ),
    );
    if (source != null) await controller.pickPhoto(source);
  }
}

class _AddMarketDialog extends StatefulWidget {
  const _AddMarketDialog({required this.controller});

  final AddPriceController controller;

  @override
  State<_AddMarketDialog> createState() => _AddMarketDialogState();
}

class _AddMarketDialogState extends State<_AddMarketDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  var _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    try {
      await widget.controller.addMarket(
        name: _nameController.text.trim(),
        address: _addressController.text.trim(),
      );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const AppText(text: 'Add new market'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a market name'
                  : null,
              decoration: const InputDecoration(labelText: 'Market name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Address (optional)',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const AppText(text: 'Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const AppText(text: 'Add market'),
        ),
      ],
    );
  }
}

class _ProductField extends StatelessWidget {
  const _ProductField({required this.controller, required this.onTap});

  final AddPriceController controller;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FieldLabel(text: 'Product'),
        const SizedBox(height: 7),
        FormField<String>(
          initialValue: controller.selectedProductId.value,
          validator: (value) =>
              controller.requiredSelection(value, 'Select a product'),
          builder: (field) => InkWell(
            onTap: () async {
              await onTap();
              field.didChange(controller.selectedProductId.value);
            },
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              isEmpty: controller.selectedProduct == null,
              decoration: InputDecoration(
                errorText: field.errorText,
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(8),
                  child: HomeProductIcon(
                    iconKey: controller.selectedProduct?.iconKey,
                    size: 36,
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 52,
                  minHeight: 52,
                ),
                suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
              ),
              child: AppText(
                text: controller.selectedProduct?.name ?? 'Select product',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MarketField extends StatelessWidget {
  const _MarketField({required this.controller, required this.onTap});

  final AddPriceController controller;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FieldLabel(text: 'Market'),
        const SizedBox(height: 7),
        FormField<String>(
          initialValue: controller.selectedMarketId.value,
          validator: (value) =>
              controller.requiredSelection(value, 'Select a market'),
          builder: (field) => InkWell(
            onTap: () async {
              await onTap();
              field.didChange(controller.selectedMarketId.value);
            },
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              isEmpty: controller.selectedMarket == null,
              decoration: InputDecoration(
                errorText: field.errorText,
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(14),
                  child: SvgPicture.asset(
                    Assets.icons.data.storefront.path,
                    width: 22,
                    height: 22,
                    colorFilter: ColorFilter.mode(
                      Theme.of(context).colorScheme.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
              ),
              child: AppText(
                text: controller.selectedMarket?.name ?? 'Select market',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        if (controller.markets.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: AppText(text: 'Add a market before recording a price.'),
          ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return AppText(
      text: text,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _SuffixBox extends StatelessWidget {
  const _SuffixBox({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      alignment: Alignment.center,
      decoration: const BoxDecoration(border: Border()),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: Theme.of(context).colorScheme.outline),
          ),
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _UnitSuffix extends StatelessWidget {
  const _UnitSuffix({required this.controller});

  final AddPriceController controller;

  @override
  Widget build(BuildContext context) {
    return _SuffixBox(
      width: 180,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: controller.selectedUnitCode.value,
          isExpanded: true,
          menuMaxHeight: MediaQuery.sizeOf(context).height * 0.4,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          borderRadius: BorderRadius.circular(10),
          items: controller.compatibleUnits
              .map(
                (unit) => DropdownMenuItem(
                  value: unit.code,
                  child: AppText(
                    text: unit.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              )
              .toList(),
          onChanged: controller.selectUnit,
        ),
      ),
    );
  }
}

class _PhotoButton extends StatelessWidget {
  const _PhotoButton({
    required this.photoPath,
    required this.onTap,
    required this.onRemove,
  });

  final String? photoPath;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(
        Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: photoPath == null ? 58 : 76,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (photoPath == null)
                  SvgPicture.asset(
                    Assets.icons.actions.camera.path,
                    width: 23,
                    height: 23,
                  )
                else
                  Padding(
                    padding: const EdgeInsets.all(7),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(photoPath!),
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                const SizedBox(width: 10),
                AppText(
                  text: photoPath == null
                      ? 'Add product or receipt photo'
                      : 'Change photo',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (photoPath != null) ...[
                  const Spacer(),
                  IconButton(
                    onPressed: onRemove,
                    icon: const Icon(Icons.close_rounded),
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
      );
    final paint = Paint()
      ..color = color.withValues(alpha: 0.65)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, math.min(distance + 6, metric.length)),
          paint,
        );
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _PickerSelection<T> {
  const _PickerSelection(this.item);

  final T item;
}

class _AddPickerItem {
  const _AddPickerItem();
}

Future<Object?> _showSearchablePicker<T>(
  BuildContext context, {
  required String title,
  required String searchHint,
  required List<T> items,
  required bool Function(T item, String query) matches,
  required String Function(T item) titleFor,
  required Widget Function(T item) leadingFor,
  required String addLabel,
  String? Function(T item)? subtitleFor,
}) {
  return showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    builder: (context) => FractionallySizedBox(
      heightFactor: 0.78,
      child: _SearchablePickerSheet<T>(
        title: title,
        searchHint: searchHint,
        items: items,
        matches: matches,
        titleFor: titleFor,
        leadingFor: leadingFor,
        addLabel: addLabel,
        subtitleFor: subtitleFor,
      ),
    ),
  );
}

class _SearchablePickerSheet<T> extends StatefulWidget {
  const _SearchablePickerSheet({
    required this.title,
    required this.searchHint,
    required this.items,
    required this.matches,
    required this.titleFor,
    required this.leadingFor,
    required this.addLabel,
    this.subtitleFor,
  });

  final String title;
  final String searchHint;
  final List<T> items;
  final bool Function(T item, String query) matches;
  final String Function(T item) titleFor;
  final Widget Function(T item) leadingFor;
  final String addLabel;
  final String? Function(T item)? subtitleFor;

  @override
  State<_SearchablePickerSheet<T>> createState() =>
      _SearchablePickerSheetState<T>();
}

class _SearchablePickerSheetState<T> extends State<_SearchablePickerSheet<T>> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _query.isEmpty
        ? widget.items
        : widget.items.where((item) => widget.matches(item, _query)).toList();
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  text: widget.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  autofocus: true,
                  onChanged: (value) => setState(() => _query = value.trim()),
                  decoration: InputDecoration(
                    hintText: widget.searchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.add_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            title: AppText(
              text: widget.addLabel,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            onTap: () => Navigator.pop(context, const _AddPickerItem()),
          ),
          const Divider(),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: AppText(
                      text: 'No matches found',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final subtitle = widget.subtitleFor?.call(item);
                      return ListTile(
                        leading: widget.leadingFor(item),
                        title: AppText(text: widget.titleFor(item)),
                        subtitle: subtitle == null || subtitle.trim().isEmpty
                            ? null
                            : AppText(text: subtitle),
                        onTap: () =>
                            Navigator.pop(context, _PickerSelection<T>(item)),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
