import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/app/theme/app_colors.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/features/home/presentation/controllers/home_controller.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_price_item.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class HomePriceSection extends StatelessWidget {
  const HomePriceSection({
    super.key,
    required this.titleKey,
    required this.movements,
    required this.increased,
    this.onViewAllTap,
    this.onMovementTap,
  });

  final String titleKey;
  final List<HomePriceMovement> movements;
  final bool increased;
  final VoidCallback? onViewAllTap;
  final ValueChanged<HomePriceMovement>? onMovementTap;

  @override
  Widget build(BuildContext context) {
    final color = increased ? AppColors.priceIncrease : AppColors.priceDecrease;
    final icon = increased
        ? Assets.icons.data.trendUp.path
        : Assets.icons.data.trendDown.path;
    return Column(
      children: [
        Row(
          children: [
            SvgPicture.asset(
              icon,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            const SizedBox(width: 10),
            AppText(
              text: titleKey.tr,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Spacer(),
            TextButton(
              onPressed: onViewAllTap,
              child: Row(
                children: [
                  AppText(text: LocaleKeys.viewAll.tr),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              for (var index = 0; index < movements.length; index++) ...[
                HomePriceItem(
                  movement: movements[index],
                  color: color,
                  onTap: onMovementTap == null
                      ? null
                      : () => onMovementTap!(movements[index]),
                ),
                if (index != movements.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
