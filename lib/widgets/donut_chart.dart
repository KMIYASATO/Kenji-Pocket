import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design_system.dart';
import '../models.dart';
import '../utils.dart';

class DonutSegment {
  const DonutSegment({required this.category, required this.amount});

  final CategoryItem category;
  final double amount;
}

class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.segments,
    required this.total,
    required this.currencySymbol,
  });

  final List<DonutSegment> segments;
  final double total;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      height: 230,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size.square(230),
            painter: _DonutPainter(segments: segments, total: total),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Gastos', style: KpText.label),
              const SizedBox(height: 4),
              Text(
                formatMoney(currencySymbol, total),
                style: const TextStyle(
                  color: KpColors.ink,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.6,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.segments, required this.total});

  final List<DonutSegment> segments;
  final double total;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final background = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 32
      ..strokeCap = StrokeCap.round
      ..color = KpColors.surfaceVariant;
    canvas.drawCircle(center, radius, background);

    if (total <= 0 || segments.isEmpty) return;

    var start = -math.pi / 2;
    for (final segment in segments) {
      final sweep = (segment.amount / total) * math.pi * 2;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 32
        ..strokeCap = StrokeCap.round
        ..color = segment.category.color;
      canvas.drawArc(rect, start, sweep - 0.02, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.segments != segments || oldDelegate.total != total;
  }
}
