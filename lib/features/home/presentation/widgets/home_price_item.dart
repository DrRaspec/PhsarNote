import 'package:flutter/material.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/features/home/presentation/controllers/home_controller.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_product_icon.dart';

class HomePriceItem extends StatelessWidget {
  const HomePriceItem({
    super.key,
    required this.movement,
    required this.color,
    this.onTap,
  });

  final HomePriceMovement movement;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final sign = movement.differenceMinor > 0 ? '+' : '';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            HomeProductIcon(iconKey: movement.product.iconKey),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    text: movement.product.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  AppText(
                    text: 'Average across markets',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AppText(
                  text:
                      '$sign${formatPriceDifference(movement.differenceMinor, movement.currencyCode)}/${movement.unitCode}',
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: color),
                ),
                AppText(
                  text: '$sign${movement.percentage.toStringAsFixed(1)}%',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: color),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String formatPriceDifference(int value, String currency) {
  if (currency.toUpperCase() == 'USD') {
    final sign = value < 0 ? '-' : '';
    return '$sign\$${(value.abs() / 100).toStringAsFixed(2)}';
  }
  return formatInteger(value);
}

String formatInteger(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final formatted = digits.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]},',
  );
  return '${negative ? '-' : ''}$formatted KHR';
}
