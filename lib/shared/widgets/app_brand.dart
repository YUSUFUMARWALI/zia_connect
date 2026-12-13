import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/localization/app_localizations.dart';

/// Brand mark. Uses an icon, never a distorted official logo image.
class AppBrandMark extends StatelessWidget {
  const AppBrandMark({super.key, this.size = 56, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        gradient: onDark ? null : AppColors.primaryGradient,
        color: onDark ? Colors.white.withValues(alpha: 0.14) : null,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(
        Icons.flight_takeoff_rounded,
        size: size * 0.52,
        color: Colors.white,
      ),
    );
  }
}

/// Brand mark with the airport name underneath.
class AppBrandHeader extends StatelessWidget {
  const AppBrandHeader({super.key, this.onDark = false, this.showAirport = true});

  final bool onDark;
  final bool showAirport;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final textColor = onDark ? Colors.white : theme.textTheme.titleLarge?.color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AppBrandMark(size: 64, onDark: onDark),
        const SizedBox(height: 16),
        Text(
          l10n.appName,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: textColor,
            letterSpacing: 1.2,
          ),
        ),
        if (showAirport) ...[
          const SizedBox(height: 4),
          Text(
            AppStrings.airportName,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: onDark ? Colors.white70 : theme.textTheme.bodySmall?.color,
            ),
          ),
        ],
      ],
    );
  }
}
