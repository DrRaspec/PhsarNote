import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class MainNavigationBar extends StatelessWidget {
  const MainNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return BottomAppBar(
      height: 78,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      surfaceTintColor: Colors.transparent,
      color: colors.surface,
      child: Row(
        children: [
          _Destination(
            path: Assets.icons.navigation.home.path,
            label: LocaleKeys.home.tr,
            selected: selectedIndex == 0,
            onTap: () => onDestinationSelected(0),
          ),
          _Destination(
            path: Assets.icons.navigation.products.path,
            label: LocaleKeys.products.tr,
            selected: selectedIndex == 1,
            onTap: () => onDestinationSelected(1),
          ),
          const SizedBox(width: 64),
          _Destination(
            path: Assets.icons.navigation.markets.path,
            label: LocaleKeys.markets.tr,
            selected: selectedIndex == 2,
            onTap: () => onDestinationSelected(2),
          ),
          _Destination(
            path: Assets.icons.navigation.settings.path,
            label: LocaleKeys.settings.tr,
            selected: selectedIndex == 3,
            onTap: () => onDestinationSelected(3),
          ),
        ],
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.path,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String path;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = selected ? colors.primary : colors.onSurfaceVariant;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              path,
              width: 23,
              height: 23,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            const SizedBox(height: 3),
            AppText(
              text: label,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: color),
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: selected ? colors.primary : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
