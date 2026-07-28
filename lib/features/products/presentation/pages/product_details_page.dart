import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/app/theme/app_colors.dart';
import 'package:phsar_note/app/theme/app_typography.dart';
import 'package:phsar_note/core/database/models/price_record.dart';
import 'package:phsar_note/core/database/models/products.dart';
import 'package:phsar_note/core/widgets/app_snackbar.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_product_icon.dart';
import 'package:phsar_note/features/products/presentation/controllers/product_details_controller.dart';
import 'package:phsar_note/features/products/presentation/widgets/price_trend_chart.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class ProductDetailsPage extends GetView<ProductDetailsController> {
  const ProductDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final product = controller.product.value;
      final colors = Theme.of(context).colorScheme;
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: Get.back,
            icon: const Icon(Icons.chevron_left_rounded, size: 32),
          ),
          title: Text(product?.name ?? 'Product details'),
          centerTitle: true,
          actions: [
            if (product != null)
              IconButton(
                onPressed: controller.toggleFavorite,
                tooltip: product.isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                icon: Icon(
                  product.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 28,
                ),
                color: product.isFavorite
                    ? colors.primary
                    : colors.onSurfaceVariant,
              ),
            if (product != null)
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (action) =>
                    _handleProductAction(context, action, product),
                itemBuilder: (menuContext) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.edit_outlined),
                      title: AppText(text: 'Edit product'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'info',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.info_outline_rounded),
                      title: AppText(text: 'Product info'),
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.delete_outline_rounded,
                        color: Theme.of(menuContext).colorScheme.error,
                      ),
                      title: AppText(
                        text: 'Delete product',
                        style: TextStyle(
                          color: Theme.of(menuContext).colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
        body: _body(context, product != null),
        bottomNavigationBar: product == null
            ? null
            : SafeArea(
                top: false,
                child: Container(
                  color: colors.surface,
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                  child: FilledButton.icon(
                    onPressed: controller.addPrice,
                    icon: const Icon(Icons.add_rounded),
                    label: AppText(
                      text: 'Add new price',
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),
              ),
      );
    });
  }

  Widget _body(BuildContext context, bool hasProduct) {
    if (controller.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.errorMessage.value != null || !hasProduct) {
      return Center(
        child: AppText(text: controller.errorMessage.value ?? 'Error'),
      );
    }

    final product = controller.product.value!;
    final latest = controller.latestPrice;
    final colors = Theme.of(context).colorScheme;
    return RefreshIndicator(
      onRefresh: controller.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Row(
            children: [
              HomeProductIcon(
                iconKey: product.iconKey,
                size: 72,
                color: _parseColor(
                  controller.category.value?.colorHex,
                  colors.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: latest == null
                    ? AppText(
                        text: 'No price yet',
                        style: Theme.of(context).textTheme.headlineMedium,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.end,
                            spacing: 7,
                            children: [
                              AppText(
                                text: _priceAmount(latest),
                                style: AppTypography.priceLarge.copyWith(
                                  fontSize: 38,
                                  height: 1.05,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 3),
                                child: AppText(
                                  text:
                                      '${latest.currencyCode.toUpperCase()}'
                                      '/${latest.normalizedUnitCode}',
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          AppText(
                            text:
                                '${controller.latestMarket?.name ?? 'Unknown market'}'
                                ' · ${_relativeDate(latest.recordedAt)}',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          if (controller.weeklyChange case final change?
                              when change != 0) ...[
                            const SizedBox(height: 10),
                            _MovementChip(
                              change: change,
                              currency: latest.currencyCode,
                            ),
                          ],
                        ],
                      ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          InkWell(
            onTap: () => _showMarketComparison(context),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  SvgPicture.asset(
                    Assets.icons.data.compare.path,
                    width: 24,
                    height: 24,
                  ),
                  const SizedBox(width: 12),
                  AppText(
                    text: 'Compare markets',
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(color: colors.primary),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          _TrendCard(controller: controller),
          const SizedBox(height: 26),
          AppText(
            text: 'Price history',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Divider(),
          if (controller.history.isEmpty)
            const _EmptyHistory()
          else
            for (var index = 0; index < controller.history.length; index++)
              _HistoryRow(
                record: controller.history[index],
                marketName:
                    controller
                        .marketsById[controller.history[index].marketId]
                        ?.name ??
                    'Unknown market',
                latest: index == 0,
              ),
        ],
      ),
    );
  }

  Future<void> _handleProductAction(
    BuildContext context,
    String action,
    Product product,
  ) async {
    switch (action) {
      case 'edit':
        await controller.editProduct();
        return;
      case 'info':
        AppSnackbar.info(
          title: 'Product info',
          message: product.note ?? 'Default unit: ${product.defaultUnitCode}',
        );
        return;
      case 'delete':
        final hasHistory = controller.history.isNotEmpty;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Delete product?'),
            content: AppText(
              text: hasHistory
                  ? 'This product will be removed from your product lists. '
                        'Its existing price history will be kept.'
                  : 'This product will be removed from your product lists.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(dialogContext).colorScheme.error,
                  foregroundColor: Theme.of(dialogContext).colorScheme.onError,
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        if (confirmed == true) await controller.deleteProduct();
        return;
    }
  }

  Future<void> _showMarketComparison(BuildContext context) async {
    final records = await controller.compareMarkets();
    if (!context.mounted) return;
    if (records.isEmpty) {
      AppSnackbar.info(
        title: 'No comparison yet',
        message: 'Add prices from more markets to compare them.',
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          itemCount: records.length,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (context, index) {
            final record = records[index];
            final market = controller.marketsById[record.marketId];
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: index == 0
                    ? Theme.of(context).colorScheme.secondary
                    : Theme.of(context).colorScheme.primary,
                child: SvgPicture.asset(
                  Assets.icons.data.storefront.path,
                  width: 20,
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).colorScheme.onPrimary,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              title: Text(market?.name ?? 'Unknown market'),
              trailing: Text(
                _fullPrice(record),
                style: AppTypography.priceMedium,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MovementChip extends StatelessWidget {
  const _MovementChip({required this.change, required this.currency});

  final int change;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final increased = change > 0;
    final color = increased ? AppColors.priceIncrease : AppColors.priceDecrease;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: .min,
        crossAxisAlignment: .center,
        children: [
          SvgPicture.asset(
            increased
                ? Assets.icons.data.trendUp.path
                : Assets.icons.data.trendDown.path,
            width: 16,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          ),

          const Gap(6),

          Text(
            '${_minorAmount(change, currency)} this week',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.controller});

  final ProductDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Obx(() {
      final latest = controller.latestPrice;
      final selectedRange = controller.rangeDays.value;
      final records = controller.trendHistory;
      return Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
              child: Row(
                children: [
                  Text(
                    'Price trend',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.only(left: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: colors.outline),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: selectedRange,
                        borderRadius: BorderRadius.circular(10),
                        items: const [
                          DropdownMenuItem(value: 30, child: Text('30 days')),
                          DropdownMenuItem(value: 90, child: Text('90 days')),
                        ],
                        onChanged: (value) {
                          if (value != null) controller.setRange(value);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 220,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 2, 12, 0),
                child: PriceTrendChart(records: records),
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  _Stat(
                    label: 'Low',
                    value: controller.lowestPrice,
                    price: latest,
                  ),
                  const SizedBox(height: 56, child: VerticalDivider()),
                  _Stat(
                    label: 'Average',
                    value: controller.averagePrice,
                    price: latest,
                  ),
                  const SizedBox(height: 56, child: VerticalDivider()),
                  _Stat(
                    label: 'High',
                    value: controller.highestPrice,
                    price: latest,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.price});

  final String label;
  final int? value;
  final PriceRecord? price;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 3),
          Text(
            value == null || price == null
                ? '—'
                : _minorAmount(value!, price!.currencyCode),
            style: AppTypography.priceMedium,
          ),
          const SizedBox(height: 2),
          Text(
            price == null
                ? ''
                : '${price!.currencyCode.toUpperCase()}'
                      '/${price!.normalizedUnitCode}',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.record,
    required this.marketName,
    required this.latest,
  });

  final PriceRecord record;
  final String marketName;
  final bool latest;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: latest ? colors.secondary : colors.primary,
            child: SvgPicture.asset(
              Assets.icons.data.storefront.path,
              width: 20,
              colorFilter: ColorFilter.mode(colors.onPrimary, BlendMode.srcIn),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              marketName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(_fullPrice(record), style: AppTypography.priceMedium),
              const SizedBox(height: 3),
              Text(
                _relativeDate(record.recordedAt),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Text(
        'No prices recorded yet. Add the first price for this product.',
        textAlign: TextAlign.center,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
      ),
    );
  }
}

String _priceAmount(PriceRecord record) =>
    _minorAmount(record.normalizedPriceMinor, record.currencyCode);

String _fullPrice(PriceRecord record) =>
    '${_priceAmount(record)} ${record.currencyCode.toUpperCase()}'
    '/${record.normalizedUnitCode}';

String _minorAmount(int minor, String currency) {
  final code = currency.toUpperCase();
  final absolute = minor.abs();
  final value = code == 'USD'
      ? (absolute / 100).toStringAsFixed(2)
      : _thousands(absolute);
  return minor < 0 ? '-$value' : value;
}

String _thousands(int value) => value.toString().replaceAllMapped(
  RegExp(r'(?<=\d)(?=(\d{3})+(?!\d))'),
  (_) => ',',
);

String _relativeDate(DateTime value) {
  final now = DateTime.now();
  final local = value.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(local.year, local.month, local.day);
  final days = today.difference(date).inDays;
  return switch (days) {
    <= 0 => LocaleKeys.today.tr,
    1 => LocaleKeys.yesterday.tr,
    >= 7 && < 14 => LocaleKeys.oneWeekAgo.tr,
    >= 14 && < 21 => LocaleKeys.twoWeeksAgo.tr,
    _ => '$days ${LocaleKeys.daysAgo.tr}',
  };
}

Color _parseColor(String? value, Color fallback) {
  if (value == null) return fallback;
  final parsed = int.tryParse(value.replaceFirst('#', ''), radix: 16);
  return parsed == null ? fallback : Color(0xFF000000 | parsed);
}
