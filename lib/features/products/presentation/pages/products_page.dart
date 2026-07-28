import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/category_localization.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/app/theme/app_colors.dart';
import 'package:phsar_note/app/theme/app_typography.dart';
import 'package:phsar_note/core/database/models/category.dart';
import 'package:phsar_note/core/database/models/price_record.dart';
import 'package:phsar_note/core/database/models/products.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_product_icon.dart';
import 'package:phsar_note/features/products/presentation/controllers/products_controller.dart';
import 'package:phsar_note/features/settings/domain/price_freshness.dart';
import 'package:phsar_note/features/settings/presentation/controllers/settings_controller.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class ProductsPage extends GetView<ProductsController> {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.errorMessage.value != null) {
          return Center(
            child: FilledButton(
              onPressed: controller.load,
              child: AppText(text: LocaleKeys.tryAgain),
            ),
          );
        }
        final freshnessDays =
            Get.find<SettingsController>().settings.value?.stableAfterDays ??
            30;

        return RefreshIndicator(
          onRefresh: () => controller.load(showLoading: false),
          child: CustomScrollView(
            controller: controller.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 22, 12, 0),
                sliver: SliverToBoxAdapter(
                  child: _Header(onAdd: controller.addProduct),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: _SearchField(
                    onChanged: controller.search,
                    filtersVisible: controller.showCategoryFilters.value,
                    onFilter: controller.toggleCategoryFilters,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _AnimatedCategoryFilter(
                  visible: controller.showCategoryFilters.value,
                  child: _CategoryFilter(
                    categories: controller.categories,
                    selectedId: controller.selectedCategoryId.value,
                    favoritesOnly: controller.favoritesOnly.value,
                    onSelected: controller.selectCategory,
                    onFavoritesSelected: controller.selectFavorites,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: Divider()),
              if (controller.products.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyProducts(),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    0,
                    20,
                    controller.isLoadingMore.value ? 16 : 110,
                  ),
                  sliver: SliverList.separated(
                    itemCount: controller.products.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final product = controller.products[index];
                      final category = controller.categoryFor(product);
                      return _ProductRow(
                        product: product,
                        categoryName: controller.categoryName(product),
                        categoryColor: _parseColor(
                          category?.colorHex,
                          Theme.of(context).colorScheme.primary,
                        ),
                        price: controller.latestPriceFor(product),
                        priceIsOutdated: isPriceOutdated(
                          controller.latestPriceFor(product)?.recordedAt,
                          freshnessDays: freshnessDays,
                        ),
                        onTap: () => controller.openDetails(product),
                        onFavorite: () => controller.toggleFavorite(product),
                      );
                    },
                  ),
                ),
              if (controller.isLoadingMore.value)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 110),
                    child: Center(
                      child: SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

class _AnimatedCategoryFilter extends StatelessWidget {
  const _AnimatedCategoryFilter({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: visible ? 1 : 0),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      child: Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 10),
        child: child,
      ),
      builder: (context, value, child) => Column(
        children: [
          const SizedBox(height: 14),
          ClipRect(
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: value,
              child: Opacity(opacity: value, child: child),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        AppText(
          text: LocaleKeys.products,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(width: 8),
        SvgPicture.asset(
          Assets.icons.brand.leafMark.path,
          width: 25,
          height: 25,
        ),
        const Spacer(),
        IconButton(
          onPressed: onAdd,
          tooltip: LocaleKeys.addProduct.tr,
          icon: const Icon(Icons.add_rounded, size: 32),
          color: colors.secondary,
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.onChanged,
    required this.filtersVisible,
    required this.onFilter,
  });

  final ValueChanged<String> onChanged;
  final bool filtersVisible;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: LocaleKeys.searchProducts.tr,
        prefixIcon: const Icon(Icons.search_rounded, size: 27),
        suffixIcon: IconButton(
          onPressed: onFilter,
          tooltip: filtersVisible
              ? LocaleKeys.hideCategories.tr
              : LocaleKeys.showCategories.tr,
          icon: SvgPicture.asset(
            Assets.icons.actions.filter.path,
            width: 23,
            height: 23,
            colorFilter: ColorFilter.mode(
              filtersVisible ? colors.secondary : colors.onSurfaceVariant,
              BlendMode.srcIn,
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({
    required this.categories,
    required this.selectedId,
    required this.favoritesOnly,
    required this.onSelected,
    required this.onFavoritesSelected,
  });

  final List<Category> categories;
  final String? selectedId;
  final bool favoritesOnly;
  final ValueChanged<String?> onSelected;
  final VoidCallback onFavoritesSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _CategoryChip(
            label: LocaleKeys.all.tr,
            selected: selectedId == null && !favoritesOnly,
            onTap: () => onSelected(null),
          ),
          const SizedBox(width: 10),
          _CategoryChip(
            label: LocaleKeys.favorites.tr,
            icon: Icons.favorite_outline_rounded,
            selected: favoritesOnly,
            onTap: onFavoritesSelected,
          ),
          for (final category in categories) ...[
            const SizedBox(width: 10),
            _CategoryChip(
              label: category.localizedName,
              selected: selectedId == category.id,
              onTap: () => onSelected(category.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: selected ? colors.secondaryContainer : colors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? colors.secondary : colors.outline,
          ),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 17,
                color: selected ? colors.secondary : colors.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: selected ? colors.secondary : colors.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.categoryName,
    required this.categoryColor,
    required this.price,
    required this.priceIsOutdated,
    required this.onTap,
    required this.onFavorite,
  });

  final Product product;
  final String categoryName;
  final Color categoryColor;
  final PriceRecord? price;
  final bool priceIsOutdated;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          children: [
            HomeProductIcon(
              iconKey: product.iconKey,
              size: 56,
              color: categoryColor,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          text: product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 5),
                        AppText(
                          text: categoryName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AppText(
                          text: _formatPrice(price),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.priceMedium,
                        ),
                        const SizedBox(height: 5),
                        AppText(
                          text: _relativeDate(price?.recordedAt),
                          maxLines: 1,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: priceIsOutdated
                                    ? AppColors.outdated
                                    : colors.onSurfaceVariant,
                                fontWeight: priceIsOutdated
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            IconButton(
              onPressed: onFavorite,
              tooltip: product.isFavorite
                  ? 'Remove from favorites'
                  : 'Add to favorites',
              icon: Icon(
                product.isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
              ),
              color: product.isFavorite
                  ? colors.primary
                  : colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyProducts extends StatelessWidget {
  const _EmptyProducts();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 40, 28, 120),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: colors.primary),
          const SizedBox(height: 16),
          Text(
            'No products found',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Try another search or add a new product.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

String _formatPrice(PriceRecord? price) {
  if (price == null) return 'No price';
  final currency = price.currencyCode.toUpperCase();
  final amount = currency == 'USD'
      ? (price.normalizedPriceMinor / 100).toStringAsFixed(2)
      : _withThousands(price.normalizedPriceMinor);
  return '$amount $currency/${price.normalizedUnitCode}';
}

String _withThousands(int value) {
  final digits = value.toString();
  return digits.replaceAllMapped(
    RegExp(r'(?<=\d)(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
}

String _relativeDate(DateTime? value) {
  if (value == null) return 'No records';
  final now = DateTime.now();
  final local = value.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(local.year, local.month, local.day);
  final days = today.difference(date).inDays;
  return switch (days) {
    <= 0 => LocaleKeys.today.tr,
    1 => LocaleKeys.yesterday.tr,
    _ => '$days ${LocaleKeys.daysAgo.tr}',
  };
}

Color _parseColor(String? value, Color fallback) {
  if (value == null) return fallback;
  final hex = value.replaceFirst('#', '');
  final parsed = int.tryParse(hex, radix: 16);
  return parsed == null ? fallback : Color(0xFF000000 | parsed);
}
