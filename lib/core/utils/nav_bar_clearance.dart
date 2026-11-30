import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Clearance helpers for the tab screens hosted by the application shell.
///
/// `MainShell` draws its floating `LiquidGlassBottomNavBar` on top of the body
/// (`extendBody: true`), so scrollable tab content has to reserve the dock's
/// real height instead of a magic number. Keep these values in sync with
/// `liquid_glass_bottom_nav_bar.dart` (68.h glass + 14.h bottom margin).
abstract final class NavBarClearance {
  /// Height of the floating glass dock.
  static double get barHeight => 68.h;

  /// Gap between the dock and the bottom safe area.
  static double get barMargin => 14.h;

  /// Breathing room between the last list item and the dock.
  static double get contentGap => 12.h;

  /// Total vertical space to reserve below scrollable tab content: the dock,
  /// its margin, a small content gap and the device bottom inset.
  static double of(BuildContext context) =>
      barHeight + barMargin + contentGap + MediaQuery.paddingOf(context).bottom;

  /// Ready-to-use bottom padding for lists rendered inside the shell.
  static EdgeInsets padding(BuildContext context) =>
      EdgeInsets.only(bottom: of(context));
}
