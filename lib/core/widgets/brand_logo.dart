import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../constants/brand.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.height = 40});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      Brand.logoAsset,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => _FallbackLogo(height: height),
    );
  }
}

/// Wordmark matching official INTER (grey) + COCINA (red).
class _FallbackLogo extends StatelessWidget {
  const _FallbackLogo({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final size = height * 0.55;
    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          height: 1,
        ),
        children: const [
          TextSpan(
            text: 'INTER',
            style: TextStyle(color: AppColors.brandGrey),
          ),
          TextSpan(
            text: 'COCINA',
            style: TextStyle(color: AppColors.brandRed),
          ),
        ],
      ),
    );
  }
}

class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.fontSize = 28});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
        children: const [
          TextSpan(text: 'INTER', style: TextStyle(color: AppColors.brandGrey)),
          TextSpan(text: 'COCINA', style: TextStyle(color: AppColors.brandRed)),
        ],
      ),
    );
  }
}
