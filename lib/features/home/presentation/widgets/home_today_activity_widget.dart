import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class HomeTodayActivityWidget extends StatelessWidget {
  const HomeTodayActivityWidget({
    super.key,
    required this.activityCount,
    this.onTap,
  });

  final int activityCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: .circular(8),
        child: Container(
          padding: const .all(16),
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.secondaryContainer.withValues(alpha: 0.5),
            borderRadius: .circular(8.0),
            border: .all(
              color: Theme.of(
                context,
              ).colorScheme.secondary.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: .center,
                  children: [
                    Container(
                      padding: const .all(12),
                      decoration: BoxDecoration(
                        shape: .circle,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      child: SvgPicture.asset(
                        Assets.icons.data.chartLine.path,
                        width: 32,
                        height: 32,
                        colorFilter: .mode(
                          Theme.of(context).colorScheme.onSecondary,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    const Gap(16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          AppText(
                            text: LocaleKeys.todayActivity,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const Gap(4),
                          AppText(
                            text:
                                '$activityCount ${LocaleKeys.priceRecordAdded.tr.toLowerCase()}',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(12),
              SvgPicture.asset(
                Assets.illustrations.activityClipboard.path,
                width: 70,
                height: 70,
              ),
              const Gap(4),
              Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
