import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/app/theme/app_colors.dart';
import 'package:phsar_note/core/database/models/price_record.dart';
import 'package:phsar_note/core/database/models/products.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/features/home/presentation/controllers/home_controller.dart';
import 'package:phsar_note/features/home/presentation/pages/favorites_manager_page.dart';
import 'package:phsar_note/features/home/presentation/pages/price_change_report_page.dart';
import 'package:phsar_note/features/home/presentation/pages/today_activity_page.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_price_item.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_price_section.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_product_icon.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_today_activity_widget.dart';
import 'package:phsar_note/features/markets/presentation/controllers/markets_controller.dart';
import 'package:phsar_note/features/products/presentation/controllers/products_controller.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.errorMessage.value != null) {
          return _ErrorView(onRetry: controller.load);
        }
        if (!controller.hasPriceData.value) {
          return RefreshIndicator(
            onRefresh: controller.load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
              children: [
                _Header(showSubtitle: false),
                const SizedBox(height: 54),
                _EmptyHome(
                  onAddPrice: () async {
                    final saved = await Get.toNamed(AppRoutes.addPrice);
                    if (saved == true) {
                      await Future.wait([
                        controller.load(),
                        if (Get.isRegistered<ProductsController>())
                          Get.find<ProductsController>().load(
                            showLoading: false,
                          ),
                        if (Get.isRegistered<MarketsController>())
                          Get.find<MarketsController>().load(),
                      ]);
                    }
                  },
                  onSetupFavorites: () async {
                    await Get.to(() => const FavoritesManagerPage());
                    await controller.load();
                  },
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: controller.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
            children: [
              _Header(),
              const SizedBox(height: 24),
              if (controller.todayActivityCount.value > 0) ...[
                HomeTodayActivityWidget(
                  activityCount: controller.todayActivityCount.value,
                  onTap: () => Get.to(
                    () => TodayActivityPage(
                      activities: controller.todayActivities.toList(),
                    ),
                  ),
                ),
              ],
              if (controller.increases.isNotEmpty) ...[
                const SizedBox(height: 22),
                HomePriceSection(
                  titleKey: LocaleKeys.priceIncreased,
                  movements: controller.increases.take(2).toList(),
                  increased: true,
                  onMovementTap: (movement) =>
                      controller.openProduct(movement.product),
                  onViewAllTap: () => Get.to(
                    () => PriceChangeReportPage(
                      title: LocaleKeys.priceIncreased.tr,
                      movements: controller.increases.toList(),
                      increased: true,
                    ),
                  ),
                ),
              ],
              if (controller.decreases.isNotEmpty) ...[
                const SizedBox(height: 22),
                HomePriceSection(
                  titleKey: LocaleKeys.priceDecreased,
                  movements: controller.decreases.take(2).toList(),
                  increased: false,
                  onMovementTap: (movement) =>
                      controller.openProduct(movement.product),
                  onViewAllTap: () => Get.to(
                    () => PriceChangeReportPage(
                      title: LocaleKeys.priceDecreased.tr,
                      movements: controller.decreases.toList(),
                      increased: false,
                    ),
                  ),
                ),
              ],
              if (controller.allProducts.isNotEmpty) ...[
                const SizedBox(height: 22),
                _FavoriteProducts(
                  items: controller.favorites,
                  onManage: () => Get.to(() => const FavoritesManagerPage()),
                  onProductTap: controller.openProduct,
                ),
              ],
              if (controller.cheapestMarket.value != null) ...[
                const SizedBox(height: 22),
                _CheapestMarket(
                  result: controller.cheapestMarket.value!,
                  onTap: () => controller.openMarket(
                    controller.cheapestMarket.value!.market,
                  ),
                ),
              ],
            ],
          ),
        );
      }),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.showSubtitle = true});

  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text.rich(
              TextSpan(
                text: 'Phsar',
                children: [
                  TextSpan(
                    text: 'Note',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            SvgPicture.asset(Assets.icons.brand.leafMark.path, width: 26),
          ],
        ),
        if (showSubtitle) ...[
          const SizedBox(height: 2),
          AppText(
            text: LocaleKeys.homeSubtitle.tr,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _FavoriteProducts extends StatelessWidget {
  const _FavoriteProducts({
    required this.items,
    required this.onManage,
    required this.onProductTap,
  });

  final List<HomeFavoritePrice> items;
  final VoidCallback onManage;
  final ValueChanged<Product> onProductTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Icon(
              Icons.favorite_border,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 10),
            AppText(
              text: LocaleKeys.favoriteProducts,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Spacer(),
            TextButton(
              onPressed: onManage,
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.secondary,
              ),
              child: AppText(text: LocaleKeys.manage.tr),
            ),
          ],
        ),
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: AppText(
              text: LocaleKeys.noFavoriteProducts.tr,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1.38,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              final price = item.price;
              final accent = _favoriteAccent(context, item.product);
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onProductTap(item.product),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha:
                                Theme.of(context).brightness == Brightness.dark
                                ? .2
                                : .04,
                          ),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HomeProductIcon(
                          iconKey: item.product.iconKey,
                          size: 34,
                          color: accent,
                          showBorder: false,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                text: item.product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              if (price == null)
                                AppText(
                                  text: LocaleKeys.noPriceYet.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                )
                              else ...[
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text.rich(
                                    TextSpan(
                                      text: _priceAmount(price),
                                      children: [
                                        TextSpan(
                                          text:
                                              ' ${price.currencyCode.toUpperCase()}'
                                              '/${price.normalizedUnitCode}',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                    maxLines: 1,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleSmall,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                AppText(
                                  text: _relativeDate(price.recordedAt),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _CheapestMarket extends StatelessWidget {
  const _CheapestMarket({required this.result, required this.onTap});

  final HomeCheapestMarket result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.secondary.withValues(alpha: .3),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  Assets.icons.data.storefront.path,
                  width: 26,
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).colorScheme.onSecondary,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      text: LocaleKeys.cheapestToday.tr,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    AppText(
                      text: result.market.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                    AppText(
                      text:
                          '${LocaleKeys.bestFor.tr} ${result.wins} ${LocaleKeys.of.tr} '
                          '${result.comparableProducts} ${LocaleKeys.matchingProducts.tr}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyHome extends StatelessWidget {
  const _EmptyHome({required this.onAddPrice, required this.onSetupFavorites});

  final VoidCallback onAddPrice;
  final VoidCallback onSetupFavorites;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          Assets.illustrations.emptyPriceData.path,
          height: 132,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 22),
        AppText(
          text: LocaleKeys.startTrackingPrice,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        AppText(
          text: LocaleKeys.emptyActivityMessage,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onAddPrice,
            icon: const Icon(Icons.add_rounded),
            label: AppText(
              text: LocaleKeys.addFirstPrice,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: onSetupFavorites,
          child: AppText(text: LocaleKeys.setupFavoriteProducts),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FilledButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
        label: AppText(text: LocaleKeys.tryAgain),
      ),
    );
  }
}

String _priceAmount(PriceRecord price) {
  if (price.currencyCode.toUpperCase() == 'USD') {
    return (price.normalizedPriceMinor / 100).toStringAsFixed(2);
  }
  return formatInteger(price.normalizedPriceMinor).replaceFirst(' KHR', '');
}

Color _favoriteAccent(BuildContext context, Product product) {
  return switch (product.iconKey) {
    'chicken' || 'pork_belly' || 'beef' => AppColors.priceIncrease,
    'fish' || 'seafood' => Theme.of(context).colorScheme.secondary,
    _ => Theme.of(context).colorScheme.primary,
  };
}

String _relativeDate(DateTime date) {
  final now = DateTime.now();
  final local = date.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final observed = DateTime(local.year, local.month, local.day);
  final days = today.difference(observed).inDays;
  return switch (days) {
    0 => LocaleKeys.today.tr,
    1 => LocaleKeys.yesterday.tr,
    _ => '$days ${LocaleKeys.daysAgo.tr}',
  };
}
