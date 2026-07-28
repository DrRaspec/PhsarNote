import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/category_localization.dart';
import 'package:phsar_note/core/database/models/category.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/features/products/presentation/controllers/add_product_controller.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class AddProductPage extends GetView<AddProductController> {
  const AddProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: Get.back,
          icon: const Icon(Icons.chevron_left, size: 32),
        ),
        title: Text(controller.pageTitle),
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
                    Center(
                      child: InkWell(
                        onTap: () => _showIconPicker(context),
                        borderRadius: BorderRadius.circular(80),
                        child: Column(
                          children: [
                            Container(
                              width: 104,
                              height: 104,
                              padding: const EdgeInsets.all(25),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primaryContainer,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primary.withValues(alpha: .18),
                                ),
                              ),
                              child: SvgPicture.asset(
                                _iconPath(controller.selectedIconKey.value),
                                colorFilter: ColorFilter.mode(
                                  Theme.of(context).colorScheme.primary,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            AppText(
                              text: 'Choose icon',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 34),
                    AppText(
                      text: 'Product details',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 18),
                    const _FieldLabel(text: 'Product name'),
                    const SizedBox(height: 7),
                    TextFormField(
                      controller: controller.nameController,
                      validator: controller.validateName,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Enter product name',
                      ),
                    ),
                    const SizedBox(height: 18),
                    const _FieldLabel(text: 'Category'),
                    const SizedBox(height: 7),
                    _CategoryField(
                      category: controller.categories.firstWhereOrNull(
                        (category) =>
                            category.id == controller.selectedCategoryId.value,
                      ),
                      onTap: controller.categories.isEmpty
                          ? null
                          : () => _showCategoryPicker(context),
                    ),
                    const SizedBox(height: 18),
                    const _FieldLabel(text: 'Default unit'),
                    const SizedBox(height: 7),
                    DropdownButtonFormField<ProductUnit>(
                      initialValue: controller.selectedUnit.value,
                      isExpanded: true,
                      items: AddProductController.productUnits
                          .map(
                            (unit) => DropdownMenuItem(
                              value: unit,
                              child: AppText(text: unit.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          controller.selectedUnit.value = value;
                        }
                      },
                    ),
                    const SizedBox(height: 30),
                    AppText(
                      text: 'Preferences',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 18),
                    const _FieldLabel(text: 'Optional note'),
                    const SizedBox(height: 7),
                    TextFormField(
                      controller: controller.noteController,
                      minLines: 3,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Add a short note',
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: AppText(
                            text: 'Add to favorites',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                        Switch.adaptive(
                          value: controller.isFavorite.value,
                          onChanged: (value) =>
                              controller.isFavorite.value = value,
                        ),
                      ],
                    ),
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
                              text: controller.saveLabel,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 17,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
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

  void _showIconPicker(BuildContext context) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, _, _) => Align(
        alignment: Alignment.bottomCenter,
        child: DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.35,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) => Material(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurfaceVariant.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppText(
                    text: 'Choose product icon',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: GridView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.fromLTRB(
                        20,
                        8,
                        20,
                        20 + MediaQuery.viewPaddingOf(context).bottom,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisExtent: 76,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 12,
                          ),
                      itemCount: AddProductController.productIcons.length,
                      itemBuilder: (context, index) {
                        final key = AddProductController.productIcons[index];
                        return Center(
                          child: InkWell(
                            onTap: () {
                              controller.selectedIconKey.value = key;
                              Navigator.pop(context);
                            },
                            customBorder: const CircleBorder(),
                            child: Container(
                              width: 62,
                              height: 62,
                              padding: const EdgeInsets.all(17),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: SvgPicture.asset(
                                _iconPath(key),
                                colorFilter: ColorFilter.mode(
                                  Theme.of(context).colorScheme.primary,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      transitionBuilder: (context, animation, _, child) => SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
            .animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
        child: child,
      ),
    );
  }

  Future<void> _showCategoryPicker(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: 0.62,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 8, 10),
              child: Row(
                children: [
                  Expanded(
                    child: AppText(
                      text: 'Choose category',
                      style: Theme.of(sheetContext).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    tooltip: MaterialLocalizations.of(
                      sheetContext,
                    ).closeButtonTooltip,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.only(
                  bottom: 12 + MediaQuery.viewPaddingOf(sheetContext).bottom,
                ),
                itemCount: controller.categories.length,
                separatorBuilder: (_, _) => const Divider(indent: 20),
                itemBuilder: (context, index) {
                  final category = controller.categories[index];
                  final isSelected =
                      category.id == controller.selectedCategoryId.value;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    title: AppText(text: category.localizedName),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.pop(context, category.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (selected != null) controller.selectedCategoryId.value = selected;
  }
}

class _CategoryField extends StatelessWidget {
  const _CategoryField({required this.category, required this.onTap});

  final Category? category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        isEmpty: category == null,
        decoration: const InputDecoration(
          suffixIcon: Icon(Icons.keyboard_arrow_down_rounded),
        ),
        child: AppText(
          text: category?.localizedName ?? 'Select category',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: category == null
                ? colors.onSurfaceVariant
                : colors.onSurface,
          ),
        ),
      ),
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

String _iconPath(String key) {
  return switch (key) {
    'apple' => Assets.icons.products.apple.path,
    'beef' => Assets.icons.products.beef.path,
    'beverage' => Assets.icons.products.beverage.path,
    'bread' => Assets.icons.products.bread.path,
    'fish' => Assets.icons.products.fish.path,
    'jasmine_rice' => Assets.icons.products.jasmineRice.path,
    'chicken' => Assets.icons.products.chicken.path,
    'pork_belly' => Assets.icons.products.porkBelly.path,
    'farm_eggs' => Assets.icons.products.farmEggs.path,
    'milk' => Assets.icons.products.milk.path,
    'noodles' => Assets.icons.products.noodles.path,
    'sugar' => Assets.icons.products.sugar.path,
    'tomatoes' => Assets.icons.products.tomatoes.path,
    'cooking_oil' => Assets.icons.products.cookingOil.path,
    _ => Assets.icons.products.genericProduct.path,
  };
}
