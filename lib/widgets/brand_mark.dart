import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../theme/app_theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false, this.light = false});

  final bool compact;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 46 : 52,
          height: compact ? 46 : 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.primaryGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.electricBlue.withValues(alpha: .34),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: const Icon(Iconsax.gas_station, color: Colors.white, size: 24),
        ),
        if (!compact) ...[
          const SizedBox(width: 12),
          Text(
            'Zleet',
            style: GoogleFonts.sora(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: .4,
              color: light
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ],
    );
  }
}
