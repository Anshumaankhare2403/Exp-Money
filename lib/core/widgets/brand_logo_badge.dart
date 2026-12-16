import 'package:exp_money/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Compact branded squircle badge displaying the offline EXP Money logo mark.
class BrandLogoBadge extends StatelessWidget {
  const BrandLogoBadge({
    this.size = 42,
    this.borderRadius = 14,
    super.key,
  });

  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.1),
      decoration: BoxDecoration(
        color: AppPalette.brandBlue,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Image.asset(
        'assets/images/exp_money_wordmark.png',
        fit: BoxFit.contain,
        semanticLabel: 'EXP Money logo',
      ),
    );
  }
}
