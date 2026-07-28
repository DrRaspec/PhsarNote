import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class HomeProductIcon extends StatelessWidget {
  const HomeProductIcon({
    super.key,
    this.iconKey,
    this.size = 48,
    this.color,
    this.showBorder = true,
  });

  final String? iconKey;
  final double size;
  final Color? color;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .22),
      decoration: BoxDecoration(
        color: effectiveColor.withValues(alpha: 0.12),
        shape: BoxShape.circle,
        border: showBorder
            ? Border.all(color: effectiveColor.withValues(alpha: 0.16))
            : null,
      ),
      child: SvgPicture.asset(
        _assetPath(iconKey),
        colorFilter: ColorFilter.mode(effectiveColor, BlendMode.srcIn),
      ),
    );
  }

  String _assetPath(String? key) {
    return switch (key) {
      'apple' || 'fruits' => Assets.icons.products.apple.path,
      'beef' => Assets.icons.products.beef.path,
      'beverage' || 'beverages' => Assets.icons.products.beverage.path,
      'bread' || 'bakery' => Assets.icons.products.bread.path,
      'chicken' => Assets.icons.products.chicken.path,
      'cooking_oil' => Assets.icons.products.cookingOil.path,
      'farm_eggs' || 'eggs' => Assets.icons.products.farmEggs.path,
      'fish' || 'seafood' => Assets.icons.products.fish.path,
      'jasmine_rice' || 'grains' => Assets.icons.products.jasmineRice.path,
      'milk' || 'dairy' => Assets.icons.products.milk.path,
      'noodles' => Assets.icons.products.noodles.path,
      'pork_belly' || 'meat' => Assets.icons.products.porkBelly.path,
      'sugar' || 'pantry' => Assets.icons.products.sugar.path,
      'tomatoes' || 'vegetables' => Assets.icons.products.tomatoes.path,
      _ => Assets.icons.products.genericProduct.path,
    };
  }
}
