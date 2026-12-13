import 'package:flutter/material.dart';

/// Layout breakpoints for phone, small tablet and large tablet.
class AppBreakpoints {
  AppBreakpoints._();

  static const double tablet = 600;
  static const double wide = 900;

  static bool isTablet(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= tablet;
  }

  /// Number of columns for a service grid.
  static int gridColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= wide) return 4;
    if (width >= tablet) return 3;
    return 2;
  }

  /// Text scale used by the platform. Very large text needs looser rows.
  static bool usesLargeText(BuildContext context) {
    return MediaQuery.textScalerOf(context).scale(16) > 20;
  }
}

/// Keeps content readable on tablets and wide web windows.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = 720,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
