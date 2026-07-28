import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/features/home/presentation/controllers/home_controller.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_price_item.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_product_icon.dart';

class TodayActivityPage extends StatelessWidget {
  const TodayActivityPage({super.key, required this.activities});

  final List<HomeActivity> activities;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.todayActivity.tr)),
      body: activities.isEmpty
          ? const _EmptyActivity()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              itemCount: activities.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final activity = activities[index];
                final record = activity.record;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  leading: HomeProductIcon(
                    iconKey: activity.product?.iconKey,
                    size: 46,
                  ),
                  title: AppText(
                    text: activity.product?.name ?? LocaleKeys.unknownProduct,
                  ),
                  subtitle: AppText(
                    text:
                        '${activity.market?.name ?? LocaleKeys.unknownMarket} · '
                        '${_formatTime(record.recordedAt.toLocal())}',
                  ),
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
                  onTap: activity.product?.id == null
                      ? null
                      : () => Get.toNamed(
                          AppRoutes.productDetails,
                          arguments: activity.product!.id,
                        ),
                );
              },
            ),
    );
  }
}

class _EmptyActivity extends StatelessWidget {
  const _EmptyActivity();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_note_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 14),
            AppText(
              text: 'No prices recorded today',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
      ),
    );
  }
}

String _formatTime(DateTime value) {
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  final minute = value.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${value.hour < 12 ? 'AM' : 'PM'}';
}
