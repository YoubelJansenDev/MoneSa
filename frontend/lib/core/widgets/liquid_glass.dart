import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/monesa_theme.dart';

/// Soft ambient aurora mesh canvas behind Liquid Glass surfaces.
class LiquidBackdrop extends StatelessWidget {
  const LiquidBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ColoredBox(
      color: c.bgCanvas,
      child: Stack(
        children: [
          Positioned(
            top: -90,
            right: -70,
            child: _AuroraOrb(color: c.orb1, size: 300),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: _AuroraOrb(color: c.orb2, size: 320),
          ),
          Positioned(
            top: 220,
            left: -60,
            child: _AuroraOrb(color: c.orb3, size: 220),
          ),
          child,
        ],
      ),
    );
  }
}

class _AuroraOrb extends StatelessWidget {
  const _AuroraOrb({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// Primary frosted translucent Liquid Glass card (60 FPS optimized).
class LiquidGlassCard extends StatelessWidget {
  const LiquidGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 24,
    this.accent = false,
    this.blur = 20,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool accent;
  final double blur;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final gradient = accent
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c.emeraldSoft, c.sky.withValues(alpha: 0.12)],
          )
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c.glassBgStart, c.glassBgEnd],
          );

    final content = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: c.glassBorder),
          ),
          child: child,
        ),
      ),
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

/// Vector SVG brand logo badge (BCA, OVO, ShopeePay, GoPay, Grab, Gojek, etc.).
class BrandLogoBadge extends StatelessWidget {
  const BrandLogoBadge({super.key, required this.brandKey, this.size = 38});
  final String brandKey;
  final double size;

  @override
  Widget build(BuildContext context) {
    final safeKey = _allowedKeys.contains(brandKey) ? brandKey : 'cash';
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.3),
      child: SvgPicture.asset(
        'assets/logos/$safeKey.svg',
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }

  static const _allowedKeys = {
    'monesa',
    'bca',
    'ovo',
    'shopeepay',
    'gopay',
    'grab',
    'gojek',
    'dana',
    'mandiri',
    'bri',
    'cash',
  };
}

/// Skeleton loading block (mandatory per SECURITY.md #13).
class LiquidSkeleton extends StatelessWidget {
  const LiquidSkeleton({
    super.key,
    this.height = 18,
    this.width = double.infinity,
    this.borderRadius = 14,
  });

  final double height;
  final double width;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: c.barInactive,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
