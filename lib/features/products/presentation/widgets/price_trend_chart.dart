import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:phsar_note/app/theme/app_colors.dart';
import 'package:phsar_note/core/database/models/price_record.dart';

class PriceTrendChart extends StatelessWidget {
  const PriceTrendChart({super.key, required this.records});

  final List<PriceRecord> records;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (records.length < 2) {
      return Center(
        child: Text(
          'Add more prices to see a trend',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
      );
    }
    return CustomPaint(
      painter: _PriceTrendPainter(
        records: records,
        textStyle: Theme.of(
          context,
        ).textTheme.bodySmall!.copyWith(color: colors.onSurfaceVariant),
        lineColor: colors.primary,
        gridColor: colors.outlineVariant,
      ),
      size: Size.infinite,
    );
  }
}

class _PriceTrendPainter extends CustomPainter {
  _PriceTrendPainter({
    required this.records,
    required this.textStyle,
    required this.lineColor,
    required this.gridColor,
  });

  final List<PriceRecord> records;
  final TextStyle textStyle;
  final Color lineColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 48.0;
    const right = 8.0;
    const top = 12.0;
    const bottom = 28.0;
    final plot = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );
    final values = records
        .map((record) => record.normalizedPriceMinor.toDouble())
        .toList();
    final actualMin = values.reduce((a, b) => a < b ? a : b);
    final actualMax = values.reduce((a, b) => a > b ? a : b);
    final padding = (actualMax - actualMin).abs() * 0.18;
    final minValue = actualMin - (padding == 0 ? actualMin * 0.08 : padding);
    final maxValue = actualMax + (padding == 0 ? actualMax * 0.08 : padding);
    final range = maxValue - minValue;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var index = 0; index < 4; index++) {
      final fraction = index / 3;
      final y = plot.top + plot.height * fraction;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      final label = (maxValue - range * fraction).round();
      _paintText(
        canvas,
        _thousands(label),
        Offset(0, y - 7),
        width: left - 7,
        align: TextAlign.right,
      );
    }

    final line = Path();
    for (var index = 0; index < values.length; index++) {
      final x = plot.left + plot.width * index / (values.length - 1);
      final y = plot.bottom - (values[index] - minValue) / range * plot.height;
      if (index == 0) {
        line.moveTo(x, y);
      } else {
        line.lineTo(x, y);
      }
    }

    final area = Path.from(line)
      ..lineTo(plot.right, plot.bottom)
      ..lineTo(plot.left, plot.bottom)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(plot.left, plot.top),
          Offset(plot.left, plot.bottom),
          [
            AppColors.priceDecrease.withValues(alpha: 0.2),
            AppColors.priceDecrease.withValues(alpha: 0.02),
          ],
        ),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final labelIndexes = <int>{
      0,
      (records.length / 2).floor(),
      records.length - 1,
    };
    for (final index in labelIndexes) {
      final x = plot.left + plot.width * index / (records.length - 1);
      final date = records[index].recordedAt.toLocal();
      final label = '${_month(date.month)} ${date.day}';
      _paintText(
        canvas,
        label,
        Offset(x - 30, plot.bottom + 8),
        width: 60,
        align: TextAlign.center,
      );
    }
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset offset, {
    required double width,
    required TextAlign align,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: textStyle),
      textDirection: TextDirection.ltr,
      textAlign: align,
      maxLines: 1,
    )..layout(maxWidth: width);
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _PriceTrendPainter oldDelegate) {
    return oldDelegate.records != records ||
        oldDelegate.textStyle != textStyle ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor;
  }
}

String _thousands(int value) => value.toString().replaceAllMapped(
  RegExp(r'(?<=\d)(?=(\d{3})+(?!\d))'),
  (_) => ',',
);

String _month(int month) => const [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
][month - 1];
