import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/features/home/presentation/controllers/home_controller.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_product_icon.dart';

class FavoritesManagerPage extends GetView<HomeController> {
  const FavoritesManagerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.manageFavorites.tr)),
      body: Obx(() {
        final favoriteItems = controller.favorites
            .map((item) => item.product)
            .toList();
        final otherItems = controller.allProducts
            .where((product) => !product.isFavorite)
            .toList();
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const .symmetric(horizontal: 20, vertical: 8),
              sliver: SliverToBoxAdapter(
                child: AppText(
                  text: LocaleKeys.dragFavoritesToChooseDashboardOrder,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
            if (favoriteItems.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      AppText(text: LocaleKeys.noFavoriteProductsYet),
                      if (controller.allProducts.isEmpty) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final added = await Get.toNamed(
                              AppRoutes.addProduct,
                            );
                            if (added is String) await controller.load();
                          },
                          icon: const Icon(Icons.add_rounded),
                          label: AppText(text: LocaleKeys.addFirstPrice),
                        ),
                      ],
                    ],
                  ),
                ),
              )
            else
              SliverReorderableList(
                itemCount: favoriteItems.length,
                onReorderItem: controller.reorderFavorites,
                itemBuilder: (context, index) {
                  final product = favoriteItems[index];
                  return ListTile(
                    key: ValueKey(product.id),
                    leading: HomeProductIcon(
                      iconKey: product.iconKey,
                      size: 42,
                    ),
                    title: AppText(text: product.name),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: LocaleKeys.removeFavorite.tr,
                          onPressed: () => controller.toggleFavorite(product),
                          icon: const Icon(Icons.favorite_rounded),
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        ReorderableDragStartListener(
                          index: index,
                          child: const Padding(
                            padding: EdgeInsets.all(10),
                            child: Icon(Icons.drag_handle_rounded),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            if (otherItems.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 6),
                sliver: SliverToBoxAdapter(
                  child: AppText(
                    text: 'More products',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              SliverList.builder(
                itemCount: otherItems.length,
                itemBuilder: (context, index) {
                  final product = otherItems[index];
                  return ListTile(
                    leading: HomeProductIcon(
                      iconKey: product.iconKey,
                      size: 42,
                    ),
                    title: AppText(text: product.name),
                    trailing: IconButton(
                      tooltip: LocaleKeys.addFavorite.tr,
                      onPressed: () => controller.toggleFavorite(product),
                      icon: const Icon(Icons.favorite_border_rounded),
                    ),
                  );
                },
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        );
      }),
    );
  }
}
