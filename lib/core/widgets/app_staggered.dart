import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// The one list entrance animation of the app (same as Home / Messages):
/// each item fades in and slides up a little, 50 ms after the previous one.
///
///   itemBuilder: (context, index) => ReportCard(...).staggered(index),
///
/// Only the first [maxStaggered] items wait, so long lists don't feel slow.
extension AppStaggered on Widget {
  Widget staggered(int index, {int maxStaggered = 10}) {
    final step = index < maxStaggered ? index : maxStaggered;
    return animate(delay: Duration(milliseconds: 50 * step))
        .fadeIn(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        )
        .slideY(
          begin: 0.12,
          end: 0,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        );
  }
}
