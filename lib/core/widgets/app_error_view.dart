import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:found_it/core/localization/app_localizations.dart';

/// The one full-screen (or section) error state of the app: icon, title,
/// message and a Retry button. Use it for every "couldn't load" state so
/// all screens look and behave the same.
///
/// ```dart
/// AppErrorView(
///   message: _failureMessage(state.failure, l10n),
///   onRetry: () => context.read<MyCubit>().load(),
/// )
/// ```
///
/// - [title] defaults to the localized "Something went wrong".
/// - [message] must already be localized (never a raw server error).
/// - Without [onRetry] the button is hidden (for errors retrying can't fix).
/// - [compact] = smaller version for a section inside a scrolling page.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    super.key,
    required this.message,
    this.title,
    this.onRetry,
    this.icon = Icons.cloud_off_rounded,
    this.compact = false,
  });

  final String message;
  final String? title;
  final VoidCallback? onRetry;
  final IconData icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final titleText = title ?? l10n.errorViewTitle;

    final content = Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 16.w : 32.w,
          vertical: compact ? 16.h : 0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: (compact ? 52 : 72).r,
              height: (compact ? 52 : 72).r,
              decoration: BoxDecoration(
                color: colors.error.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: (compact ? 26 : 36).r, color: colors.error),
            ),
            SizedBox(height: compact ? 12.h : 16.h),
            Text(
              titleText,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: (compact ? 15 : 17).sp,
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            if (onRetry != null) ...[
              SizedBox(height: compact ? 14.h : 20.h),
              OutlinedButton.icon(
                key: const ValueKey('app_error_retry'),
                onPressed: onRetry,
                icon: Icon(Icons.refresh_rounded, size: 18.r),
                label: Text(l10n.retry),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.primary,
                  side: BorderSide(color: colors.primary.withValues(alpha: 0.5)),
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (compact) return content;
    return Center(child: SingleChildScrollView(child: content));
  }
}
