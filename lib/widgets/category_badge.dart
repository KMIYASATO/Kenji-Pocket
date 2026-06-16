import 'package:flutter/material.dart';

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
          color: category.color,
          boxShadow: [
            BoxShadow(
              color: category.color.withValues(alpha: 0.24),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(
          iconForKey(category.iconKey),
          color: Colors.white,
          size: size * 0.48,
        ),
      ),
    );
  }
}
