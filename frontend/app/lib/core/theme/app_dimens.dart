import 'package:flutter/widgets.dart';

/// Centralized dimension tokens for the app following a standard 4pt/8pt grid system.
abstract final class AppDimens {
  // ---------------------------------------------------------------------
  // Material 3 Responsive Breakpoints
  // (Compact < 600, Medium 600-839, Expanded 840+)
  // ---------------------------------------------------------------------
  static const double breakpointMobile = 600.0;
  static const double breakpointTablet = 840.0;
  static const double maxContentWidth = 1200.0; // Use with ConstrainedBox for ultra-wide monitors

  // ---------------------------------------------------------------------
  // Spacing Tokens (Paddings, Margins, and Gaps)
  // ---------------------------------------------------------------------
  static const double spacingXXS = 4.0;
  static const double spacingXS = 8.0;
  static const double spacingS = 12.0;
  static const double spacingM = 16.0; // Default safe screen padding
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;
  static const double spacingXXXL = 64.0;

  // ---------------------------------------------------------------------
  // Border Radii
  // ---------------------------------------------------------------------
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0; // Standard for cards, bottom sheets, or images
  static const Radius radiusCircular = Radius.circular(100.0);

  // ---------------------------------------------------------------------
  // Icon Sizes
  // ---------------------------------------------------------------------
  static const double iconS = 16.0;
  static const double iconM = 24.0; // Material Default
  static const double iconL = 32.0;
  static const double iconXL = 48.0;

  // ---------------------------------------------------------------------
  // Responsive Layout Helpers
  // ---------------------------------------------------------------------

  /// Calculates optimal horizontal page padding based on screen width.
  static double pagePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= breakpointTablet) return spacingXXL; // 48.0
    if (width >= breakpointMobile) return spacingXL;  // 32.0
    return spacingM;                                  // 16.0
  }

  /// Returns true if the current viewport is Compact (Mobile).
  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < breakpointMobile;

  /// Returns true if the current viewport is Medium (Tablet/Small Desktop).
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= breakpointMobile && width < breakpointTablet;
  }

  /// Returns true if the current viewport is Expanded (Desktop/Web).
  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= breakpointTablet;
}