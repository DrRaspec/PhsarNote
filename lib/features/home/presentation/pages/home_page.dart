import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';

import 'package:get/get.dart';
import 'package:phsar_note/app/localization/locale_key.dart';
import 'package:phsar_note/core/widgets/app_scaffold.dart';
import 'package:phsar_note/features/home/presentation/controllers/home_controller.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_price_section.dart';
import 'package:phsar_note/features/home/presentation/widgets/home_today_activity_widget.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: Column(
              crossAxisAlignment: .start,
              children: [
                Row(
                  mainAxisAlignment: .start,
                  crossAxisAlignment: .center,
                  children: [
                    RichText(
                      text: TextSpan(
                        text: 'Phsar',
                        style: Theme.of(context).textTheme.headlineLarge,
                        children: [
                          TextSpan(
                            text: 'Note',
                            style: Theme.of(context).textTheme.headlineLarge
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                    ),

                    SvgPicture.asset(Assets.icons.brand.leafMark.path),
                  ],
                ),
                Text(
                  LocaleKey.homeSubtitle.tr,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            centerTitle: false,
            pinned: true,
          ),
          SliverFillRemaining(
            child: Padding(
              padding: const .symmetric(horizontal: 16, vertical: 8.0),
              child: Column(
                children: [
                  const Gap(16.0),
                  HomeTodayActivityWidget(activityCount: 12),

                  const Gap(16.0),

                  HomePriceSection(
                    leadingIcon: SvgPicture.asset(
                      Assets.icons.data.trendUp.path,
                      width: 32,
                      height: 32,
                    ),
                    sectionTitle: LocaleKey.priceIncreased,
                    onViewAllTap: () {},
                  ),

                  const Gap(10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
