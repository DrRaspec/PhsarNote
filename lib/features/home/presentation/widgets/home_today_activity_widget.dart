import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:phsar_note/app/localization/locale_key.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class HomeTodayActivityWidget extends StatelessWidget {
  const HomeTodayActivityWidget({super.key, required this.activityCount});

  final int activityCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .all(16),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: .circular(8.0),
        border: .all(
          color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.3),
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
                        text: LocaleKey.todaysActivity,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),

                      const Gap(4),

                      AppText(
                        text:
                            '$activityCount ${LocaleKey.priceRecordAdded.tr.toLowerCase()}',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Gap(16),

          SvgPicture.asset(
            Assets.illustrations.activityClipboard.path,
            width: 82,
            height: 82,
          ),
        ],
      ),
    );
  }
}
