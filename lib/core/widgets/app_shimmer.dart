import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Shared loading skeletons (same look as the Home shimmer).
///
/// Use one of these instead of a bare `CircularProgressIndicator` for any
/// screen that loads a list or a details page:
///
///   if (state.isLoading) return const AppShimmerList();               // cards
///   if (state.isLoading) return const AppShimmerList.tiles();         // rows
///   if (state.isLoading) return const AppShimmerDetails();            // details
///
/// Build a custom skeleton with [AppShimmer] + [AppShimmerBox]:
///
///   AppShimmer(child: Column(children: [AppShimmerBox(height: 120.h), ...]))
class AppShimmer extends StatelessWidget {
  const AppShimmer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final highlight = isDark ? const Color(0xFF334155) : const Color(0xFFF8FAFC);

    return ExcludeSemantics(
      child: child
          .animate(onPlay: (controller) => controller.repeat())
          .shimmer(
            duration: 1400.ms,
            color: highlight.withValues(alpha: isDark ? 0.40 : 0.70),
            curve: Curves.easeInOutSine,
          ),
    );
  }
}

/// One grey placeholder block. Use inside an [AppShimmer].
class AppShimmerBox extends StatelessWidget {
  const AppShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.radius,
  });

  final double? width;
  final double height;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: appShimmerBaseColor(context),
        borderRadius: BorderRadius.circular(radius ?? 8.r),
      ),
    );
  }
}

/// Grey used by every skeleton block (dark / light).
Color appShimmerBaseColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);

enum _ShimmerItemStyle { card, tile }

/// A loading list: report-card skeletons (default) or list-tile skeletons.
class AppShimmerList extends StatelessWidget {
  /// Card skeletons: thumbnail + title + 2 lines (ReportCard / match card).
  const AppShimmerList({
    super.key,
    this.itemCount = 5,
    this.padding,
    this.bottomSpacing,
  }) : _style = _ShimmerItemStyle.card;

  /// Row skeletons: avatar + 2 lines (chats, notifications, settings).
  const AppShimmerList.tiles({
    super.key,
    this.itemCount = 7,
    this.padding,
    this.bottomSpacing,
  }) : _style = _ShimmerItemStyle.tile;

  final int itemCount;
  final EdgeInsetsGeometry? padding;

  /// Extra space after the last item (e.g. above the floating nav bar).
  final double? bottomSpacing;

  final _ShimmerItemStyle _style;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding ?? EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
        children: [
          for (var i = 0; i < itemCount; i++)
            _style == _ShimmerItemStyle.card
                ? const _CardSkeleton()
                : const _TileSkeleton(),
          SizedBox(height: bottomSpacing ?? 16.h),
        ],
      ),
    );
  }
}

/// Loading skeleton for a details screen: big image + title + info rows.
class AppShimmerDetails extends StatelessWidget {
  const AppShimmerDetails({super.key, this.padding});

  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding ?? EdgeInsets.all(16.r),
        children: [
          AppShimmerBox(height: 220.h, radius: 20.r),
          SizedBox(height: 18.h),
          Row(
            children: [
              AppShimmerBox(width: 64.w, height: 24.h, radius: 12.r),
              SizedBox(width: 8.w),
              AppShimmerBox(width: 72.w, height: 24.h, radius: 12.r),
            ],
          ),
          SizedBox(height: 14.h),
          AppShimmerBox(width: 220.w, height: 22.h),
          SizedBox(height: 20.h),
          for (var i = 0; i < 3; i++) ...[
            AppShimmerBox(height: 18.h),
            SizedBox(height: 12.h),
          ],
          SizedBox(height: 8.h),
          AppShimmerBox(height: 90.h, radius: 16.r),
        ],
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        color: isDark ? const Color(0xFF161F2E) : Colors.white,
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.03),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppShimmerBox(width: 84.r, height: 84.r, radius: 14.r),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppShimmerBox(width: 56.w, height: 18.h, radius: 9.r),
                SizedBox(height: 10.h),
                AppShimmerBox(height: 16.h),
                SizedBox(height: 8.h),
                AppShimmerBox(width: 140.w, height: 12.h),
                SizedBox(height: 8.h),
                AppShimmerBox(width: 100.w, height: 12.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TileSkeleton extends StatelessWidget {
  const _TileSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        children: [
          AppShimmerBox(width: 48.r, height: 48.r, radius: 24.r),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppShimmerBox(width: 160.w, height: 14.h),
                SizedBox(height: 8.h),
                AppShimmerBox(height: 12.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
