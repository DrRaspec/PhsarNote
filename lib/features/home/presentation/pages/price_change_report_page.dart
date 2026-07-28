import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/app/theme/app_colors.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/features/home/presentation/controllers/home_controller.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_price_item.dart';

class PriceChangeReportPage extends StatelessWidget {
  const PriceChangeReportPage({
    super.key,
    required this.title,
    required this.movements,
    required this.increased,
  });

  final String title;
  final List<HomePriceMovement> movements;
  final bool increased;

  @override
  Widget build(BuildContext context) {
    final color = increased ? AppColors.priceIncrease : AppColors.priceDecrease;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: movements.isEmpty
          ? Center(
              child: AppText(
                text: 'No price changes to show.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              itemCount: movements.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final movement = movements[index];
                return HomePriceItem(
                  movement: movement,
                  color: color,
                  onTap: () => Get.toNamed(
                    AppRoutes.productDetails,
                    arguments: movement.product.id,
                  ),
                );
              },
            ),
    );
  }
}
