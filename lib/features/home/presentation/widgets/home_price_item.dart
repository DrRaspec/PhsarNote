import 'package:flutter/material.dart';

class HomePriceItem extends StatelessWidget {
  const HomePriceItem({super.key, required this.iconPath});

  final String iconPath;

  @override
  Widget build(BuildContext context) {
    return Container(padding: const .all(8));
  }
}
