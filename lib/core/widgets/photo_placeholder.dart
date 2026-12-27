import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Neutral branded panel shown where a real INTERCOCINA product photo will go.
/// Replace with Image.asset(...) once official photos are supplied.
class PhotoPlaceholder extends StatelessWidget {
  const PhotoPlaceholder({super.key, this.icon = Icons.chair_outlined});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3F3F4), Color(0xFFE2E3E4)],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 44, color: AppColors.brandGrey),
    );
  }
}
