import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../models/app_theme.dart';

/// Priority badge with a shimmer sweep animation.
class ShimmerBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;

  const ShimmerBadge({
    super.key,
    required this.label,
    required this.color,
    required this.bgColor,
  });

  factory ShimmerBadge.fromPriority(String priority) {
    return ShimmerBadge(
      label: priority,
      color: AppTheme.priorityColor(priority),
      bgColor: AppTheme.priorityBg(priority),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: color,
      highlightColor: Colors.white.withValues(alpha: 0.85),
      period: const Duration(milliseconds: 2200),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: color.withValues(alpha: 0.45), width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
