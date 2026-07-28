import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AppText extends StatelessWidget {
  const AppText({
    super.key,
    required this.text,
    this.enabledTranslation = true,
    this.enabledResponsive = true,
    this.maxLines,
    this.overflow,
    this.locale,
    this.textAlign,
    this.color,
    this.fontSize,
    this.style,
  });

  final String text;
  final bool enabledTranslation;
  final bool enabledResponsive;
  final int? maxLines;
  final TextOverflow? overflow;
  final Locale? locale;
  final TextAlign? textAlign;
  final Color? color;
  final double? fontSize;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final textFontSize =
        fontSize ??
        style?.fontSize ??
        Theme.of(context).textTheme.bodyMedium?.fontSize ??
        13;

    return Text(
      enabledTranslation ? text.tr : text,
      maxLines: maxLines ?? 1,
      overflow: overflow ?? TextOverflow.ellipsis,
      locale: locale ?? Get.locale,
      textAlign: textAlign ?? TextAlign.start,
      style: (style ?? Theme.of(context).textTheme.bodyMedium)?.copyWith(
        fontSize: enabledResponsive ? textFontSize.sp : textFontSize,
        color: color,
      ),
    );
  }
}
