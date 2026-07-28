import 'package:flutter/material.dart';
import 'package:phsar_note/core/widgets/app_text.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    this.onPressed,
    this.padding,
    this.color,
    this.borderRadius,
    this.border,
    required this.text,
    this.textStyle,
    this.leading,
    this.trailing,
  });

  final VoidCallback? onPressed;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final BorderRadiusGeometry? borderRadius;
  final BoxBorder? border;
  final String text;
  final TextStyle? textStyle;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: padding ?? const .symmetric(vertical: 18, horizontal: 16),
        decoration: BoxDecoration(
          color: color ?? Theme.of(context).colorScheme.primary,
          borderRadius: borderRadius ?? .circular(8),
          border: border,
        ),
        child: Row(
          mainAxisAlignment: .center,
          crossAxisAlignment: .center,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 8)],

            AppText(
              text: text,
              style:
                  textStyle ??
                  Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
            ),

            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    );
  }
}
