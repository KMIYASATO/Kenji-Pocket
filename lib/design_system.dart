import 'package:flutter/material.dart';

abstract final class KpColors {
  static const ink = Color(0xFF111827);
  static const muted = Color(0xFF64748B);
  static const subtle = Color(0xFF94A3B8);
  static const canvas = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF1F5F9);
  static const primary = Color(0xFF2563EB);
  static const primaryContainer = Color(0xFFDBEAFE);
  static const success = Color(0xFF10B981);
  static const successContainer = Color(0xFFD1FAE5);
  static const danger = Color(0xFFEF4444);
  static const dangerContainer = Color(0xFFFEE2E2);
  static const border = Color(0xFFE2E8F0);
}

abstract final class KpSpace {
  static const x1 = 8.0;
  static const x2 = 16.0;
  static const x3 = 24.0;
  static const x4 = 32.0;
  static const x6 = 48.0;
}

abstract final class KpRadius {
  static const sm = 14.0;
  static const md = 18.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract final class KpText {
  static const title = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.6,
    color: KpColors.ink,
  );

  static const section = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
    color: KpColors.ink,
  );

  static const bodyStrong = TextStyle(
    fontWeight: FontWeight.w800,
    color: KpColors.ink,
  );

  static const secondary = TextStyle(
    color: KpColors.muted,
    fontSize: 13,
    height: 1.35,
  );

  static const label = TextStyle(
    color: KpColors.subtle,
    fontSize: 12,
    fontWeight: FontWeight.w700,
  );
}

const kpPagePadding = EdgeInsets.fromLTRB(
  KpSpace.x3,
  KpSpace.x1,
  KpSpace.x3,
  104,
);

BoxDecoration kpSurface({
  Color color = KpColors.surface,
  double radius = KpRadius.lg,
  bool elevated = false,
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: elevated
        ? const [
            BoxShadow(
              color: Color(0x120F172A),
              blurRadius: 28,
              offset: Offset(0, 16),
            ),
          ]
        : null,
  );
}

class KpSectionHeader extends StatelessWidget {
  const KpSectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: KpText.section)),
        ?trailing,
      ],
    );
  }
}
