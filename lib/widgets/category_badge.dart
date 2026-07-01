import 'package:flutter/material.dart';

import '../design_system.dart';
import '../models.dart';

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    super.key,
    required this.category,
    this.size = 48,
    this.opacity = 1,
  });

  final CategoryItem category;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: category.color.withValues(alpha: 0.14),
          boxShadow: [
            BoxShadow(
              color: category.color.withValues(alpha: 0.14),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          iconForKey(category.iconKey),
          color: category.color.computeLuminance() > 0.62
              ? KpColors.ink
              : category.color,
          size: size * 0.48,
        ),
      ),
    );
  }
}
