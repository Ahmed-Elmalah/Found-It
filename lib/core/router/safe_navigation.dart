import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Navigation that ignores double taps.
///
/// A fast double tap on a card or button used to call `context.push` twice
/// and open the same screen twice. `pushOnce` ignores any push that comes
/// within [SafeNavigation.cooldown] of the previous one, app-wide.
///
///   onTap: () => context.pushOnce(AppRoutes.reportDetailsPath(report.id)),
///
/// It returns the same Future as `push` (the result of the pushed screen),
/// or a Future that completes with `null` when the tap was ignored.
extension SafeNavigation on BuildContext {
  static const Duration cooldown = Duration(milliseconds: 600);

  static DateTime? _lastPushAt;

  /// Clears the cooldown (tests only).
  @visibleForTesting
  static void resetForTest() => _lastPushAt = null;

  Future<T?> pushOnce<T extends Object?>(String location, {Object? extra}) {
    final now = DateTime.now();
    final last = _lastPushAt;
    if (last != null && now.difference(last) < cooldown) {
      return Future<T?>.value();
    }
    _lastPushAt = now;
    return push<T>(location, extra: extra);
  }
}
