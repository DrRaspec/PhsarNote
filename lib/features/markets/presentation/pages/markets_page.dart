import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/features/markets/presentation/controllers/markets_controller.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class MarketsPage extends GetView<MarketsController> {
  const MarketsPage({super.key});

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
            child: FilledButton.icon(
              onPressed: controller.load,
              icon: const Icon(Icons.refresh_rounded),
              label: const AppText(text: 'Try again'),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: controller.load,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 18),
                sliver: SliverToBoxAdapter(
                  child: AppText(
                    text: 'Markets',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ),
              ),
              if (controller.markets.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: AppText(
                      text: 'No markets yet.\nAdd one while recording a price.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                  sliver: SliverList.separated(
                    itemCount: controller.markets.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, index) {
                      final market = controller.markets[index];
                      final records = controller.recordsFor(market);
                      final productCount = records
                          .map((record) => record.productId)
                          .toSet()
                          .length;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        leading: CircleAvatar(
                          radius: 24,
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primaryContainer,
                          child: SvgPicture.asset(
                            Assets.icons.data.storefront.path,
                            width: 24,
                            colorFilter: ColorFilter.mode(
                              Theme.of(context).colorScheme.primary,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                        title: AppText(text: market.name),
                        subtitle: AppText(
                          text: market.address?.trim().isNotEmpty == true
                              ? '${market.address} · $productCount products'
                              : '$productCount products with prices',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => controller.openMarket(market),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
