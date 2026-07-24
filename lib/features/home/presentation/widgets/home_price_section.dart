import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:phsar_note/app/localization/locale_key.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class HomePriceSection extends StatelessWidget {
  const HomePriceSection({
    super.key,
    this.leadingIcon,
    required this.sectionTitle,
    this.onViewAllTap,
  });

  final Widget? leadingIcon;
  final String sectionTitle;
  final VoidCallback? onViewAllTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            leadingIcon ?? const SizedBox.shrink(),
            const Gap(8.0),
            AppText(
              text: sectionTitle,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: .w500),
            ),
            const Spacer(),
            GestureDetector(
              onTap: onViewAllTap,
              child: Row(
                mainAxisSize: .min,
                crossAxisAlignment: .center,
                children: [
                  AppText(
                    text: LocaleKey.viewAll,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),

                  const Gap(6),

                  SvgPicture.asset(
                    Assets.icons.actions.chevronRight.path,
                    width: 18,
                    height: 18,
                    colorFilter: .mode(
                      Theme.of(context).colorScheme.secondary,
                      .srcIn,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
