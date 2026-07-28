import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/app/shell/main_navigation_bar.dart';
import 'package:phsar_note/app/shell/main_shell_controller.dart';
import 'package:phsar_note/features/home/presentation/pages/home_page.dart';
import 'package:phsar_note/features/home/presentation/controllers/home_controller.dart';
import 'package:phsar_note/features/markets/presentation/pages/markets_page.dart';
import 'package:phsar_note/features/products/presentation/controllers/products_controller.dart';
import 'package:phsar_note/features/products/presentation/pages/products_page.dart';
import 'package:phsar_note/features/settings/presentation/pages/settings_page.dart';

class MainShellPage extends GetView<MainShellController> {
  const MainShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Scaffold(
        body: IndexedStack(
          index: controller.selectedIndex.value,
          children: [
            const HomeView(),
            const ProductsPage(),
            const MarketsPage(),
            const SettingsPage(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final productId = await Get.toNamed(AppRoutes.addProduct);
            if (productId is String && Get.isRegistered<ProductsController>()) {
              await Get.find<ProductsController>().load(showLoading: false);
            }
            if (productId is String && Get.isRegistered<HomeController>()) {
              await Get.find<HomeController>().load();
            }
          },
          shape: const CircleBorder(),
          child: const Icon(Icons.add, size: 34),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: MainNavigationBar(
          selectedIndex: controller.selectedIndex.value,
          onDestinationSelected: controller.selectTab,
        ),
      );
    });
  }
}
