import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_price_item.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_product_icon.dart';
import 'package:phsar_note/features/markets/presentation/controllers/market_details_controller.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class MarketDetailsPage extends GetView<MarketDetailsController> {
  const MarketDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Market details')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final market = controller.market.value;
        if (market == null) {
          return Center(
            child: AppText(text: controller.errorMessage.value ?? 'Error'),
          );
        }
        final prices = controller.availablePrices;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  child: SvgPicture.asset(
                    Assets.icons.data.storefront.path,
                    width: 32,
                    colorFilter: ColorFilter.mode(
                      Theme.of(context).colorScheme.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        text: market.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      if (market.address?.trim().isNotEmpty == true)
                        AppText(
                          text: market.address!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            AppText(
              text: 'Available prices',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (prices.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: AppText(
                  text: 'No prices recorded at this market yet.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              )
            else
              for (final record in prices) ...[
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 5),
                  leading: HomeProductIcon(
                    iconKey: controller.productsById[record.productId]?.iconKey,
                    size: 46,
                  ),
                  title: AppText(
                    text:
                        controller.productsById[record.productId]?.name ??
                        'Unknown product',
                  ),
                  subtitle: AppText(text: _relativeDate(record.recordedAt)),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      AppText(
                        text: formatPriceDifference(
                          record.normalizedPriceMinor,
                          record.currencyCode,
                        ),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      AppText(
                        text: '/${record.normalizedUnitCode}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  onTap: () => controller.openProduct(record.productId),
                ),
                const Divider(),
              ],
          ],
        );
      }),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton.icon(
          onPressed: controller.addPrice,
          icon: const Icon(Icons.add_rounded),
          label: AppText(
            text: 'Add price at this market',
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }
}

String _relativeDate(DateTime value) {
  final date = value.toLocal();
  final now = DateTime.now();
  final difference = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(date.year, date.month, date.day)).inDays;
  return switch (difference) {
    0 => LocaleKeys.today.tr,
    1 => LocaleKeys.yesterday.tr,
    _ => '$difference ${LocaleKeys.daysAgo.tr}',
  };
}
