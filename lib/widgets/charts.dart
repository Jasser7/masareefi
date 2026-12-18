import "dart:math" as math;

import "package:flutter/material.dart";

/// رسوم مرسومة يدويًا بـ CustomPainter — من غير أي مكتبة رسوم.

/// شريحة واحدة في رسم الدونات.
class DonutSlice {
  final String label;
  final double value;
  final Color color;

  const DonutSlice({
    required this.label,
    required this.value,
    required this.color,
  });
}

/// رسم دونات لتوزيع المصروفات على التصنيفات.
class DonutChart extends StatelessWidget {
  final List<DonutSlice> slices;
  final String centerTitle;
  final String centerValue;
  final double size;

  const DonutChart({
    super.key,
    required this.slices,
    required this.centerTitle,
    required this.centerValue,
    this.size = 190,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(
              slices: slices,
              trackColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(centerTitle, style: theme.textTheme.bodySmall),
              Text(
                centerValue,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<DonutSlice> slices;
  final Color trackColor;

  _DonutPainter({required this.slices, required this.trackColor});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 26.0;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    final total = slices.fold(0.0, (sum, s) => sum + s.value);
    if (total <= 0) return;

    var startAngle = -math.pi / 2;
    for (final slice in slices) {
      final sweep = (slice.value / total) * math.pi * 2;
      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      // فجوة صغيرة بين الشرائح عشان تبان منفصلة.
      final gap = slices.length > 1 ? 0.02 : 0.0;
      canvas.drawArc(rect, startAngle + gap / 2, sweep - gap, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) =>
      oldDelegate.slices != slices || oldDelegate.trackColor != trackColor;
}

/// عمود واحد في رسم الأعمدة (دخل ومصروف لشهر).
class MonthBar {
  final String label;
  final double income;
  final double expense;

  const MonthBar({
    required this.label,
    required this.income,
    required this.expense,
  });
}

/// رسم أعمدة يقارن الدخل بالمصروف لكل شهر.
class MonthlyBarsChart extends StatelessWidget {
  final List<MonthBar> bars;
  final Color incomeColor;
  final Color expenseColor;
  final double height;

  const MonthlyBarsChart({
    super.key,
    required this.bars,
    required this.incomeColor,
    required this.expenseColor,
    this.height = 170,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxValue = bars.fold(
      0.0,
      (m, b) => math.max(m, math.max(b.income, b.expense)),
    );
    return Column(
      children: [
        SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final bar in bars)
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _bar(bar.income, maxValue, incomeColor, height),
                      const SizedBox(width: 4),
                      _bar(bar.expense, maxValue, expenseColor, height),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final bar in bars)
              Expanded(
                child: Text(
                  bar.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _legendDot(incomeColor, "دخل", theme),
            const SizedBox(width: 20),
            _legendDot(expenseColor, "مصروف", theme),
          ],
        ),
      ],
    );
  }

  Widget _bar(double value, double maxValue, Color color, double height) {
    final ratio = maxValue <= 0 ? 0.0 : value / maxValue;
    return Container(
      width: 16,
      height: math.max(4.0, ratio * (height - 8)),
      decoration: BoxDecoration(
        color: color,
        borderRadius:
            const BorderRadiusDirectional.vertical(top: Radius.circular(5)),
      ),
    );
  }

  Widget _legendDot(Color color, String label, ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
