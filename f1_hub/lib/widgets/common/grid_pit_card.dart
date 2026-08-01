import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class GridPitCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? backgroundColor;
  final bool isActive;
  final VoidCallback? onTap;

  const GridPitCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.backgroundColor,
    this.isActive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final defaultBorderColor = isActive ? AppColors.f1Red : AppColors.border;
    final defaultBgColor = isActive
        ? AppColors.f1Red.withOpacity(0.05)
        : AppColors.backgroundCard;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: ShapeDecoration(
          color: backgroundColor ?? defaultBgColor,
          shape: BeveledRectangleBorder(
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(14),
              bottomLeft: Radius.circular(14),
            ),
            side: BorderSide(
              color: borderColor ?? defaultBorderColor,
              width: 1, // Hairline border
            ),
          ),
        ),
        child: child,
      ),
    );
  }
}
