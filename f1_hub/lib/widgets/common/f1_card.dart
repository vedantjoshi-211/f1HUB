import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class F1Card extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;
  final Gradient? gradient;
  final List<BoxShadow>? shadows;
  final Color? color;
  final Border? border;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const F1Card({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.gradient,
    this.shadows,
    this.color,
    this.border,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        margin: margin,
        decoration: BoxDecoration(
          gradient: gradient ?? AppColors.cardGradient,
          borderRadius: BorderRadius.circular(borderRadius ?? AppSpacing.radiusLg),
          boxShadow: shadows ?? AppShadows.cardShadow,
          border: border ?? Border.all(color: AppColors.border, width: 0.5),
          color: gradient == null ? (color ?? AppColors.backgroundCard) : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius ?? AppSpacing.radiusLg),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Glassmorphism card variant with frosted glass effect
class F1GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final Color glassColor;

  const F1GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.onTap,
    this.width,
    this.height,
    this.glassColor = const Color(0x22FFFFFF),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        margin: margin,
        decoration: BoxDecoration(
          color: glassColor,
          borderRadius: BorderRadius.circular(borderRadius ?? AppSpacing.radiusLg),
          border: Border.all(
            color: Colors.white.withOpacity(0.08),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius ?? AppSpacing.radiusLg),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Red accent card — used for highlights and featured items
class F1RedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const F1RedCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        margin: margin,
        decoration: BoxDecoration(
          gradient: AppColors.redAccentGradient,
          borderRadius: BorderRadius.circular(borderRadius ?? AppSpacing.radiusLg),
          boxShadow: AppShadows.redGlow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius ?? AppSpacing.radiusLg),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
            child: child,
          ),
        ),
      ),
    );
  }
}
