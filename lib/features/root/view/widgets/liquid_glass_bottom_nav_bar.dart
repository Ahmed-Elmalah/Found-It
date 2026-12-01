import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:found_it/core/localization/app_localizations.dart';
import 'package:found_it/core/utils/nav_bar_clearance.dart';

/// An ultra-clear Frosted Glass Navigation Bar built purely with Flutter native widgets
/// ([BackdropFilter], [ClipRRect], and smooth spring animations).
///
/// Features:
/// - **Native Frosted Glass:** Uses [BackdropFilter] with [ImageFilter.blur] for silky smooth,
///   zero-dependency glassmorphism compatible across all platforms.
/// - **Sliding Glass Loupe:** Elastic spring physics animating the active indicator capsule.
/// - **5 Slots:** Home, Explore, Center Report Button (with Plus `+` icon), Messages (with badge `2`), Profile.
/// - **Glowing Indicator:** Soft glowing primary dot beneath the active tab.
class LiquidGlassBottomNavBar extends StatefulWidget {
  const LiquidGlassBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onReportTap,
    this.unreadMessagesCount = 0,
  });

  /// Active tab index among the 4 destinations:
  /// 0: Home, 1: Explore, 2: Messages, 3: Profile.
  final int currentIndex;

  /// Callback when a tab is tapped.
  final ValueChanged<int> onTap;

  /// Callback when the center Plus button is tapped.
  final VoidCallback onReportTap;

  /// Realtime unread messages count for the Messages tab badge.
  final int unreadMessagesCount;

  @override
  State<LiquidGlassBottomNavBar> createState() => _LiquidGlassBottomNavBarState();
}

class _LiquidGlassBottomNavBarState extends State<LiquidGlassBottomNavBar>
    with TickerProviderStateMixin {
  late final AnimationController _motionController;
  late final AnimationController _plusTapController;

  late Animation<double> _alignmentAnimation;
  late Animation<double> _stretchAnimation;

  double _previousAlignmentX = -1.0;
  double _currentAlignmentX = -1.0;

  @override
  void initState() {
    super.initState();
    _currentAlignmentX = _getAlignmentForIndex(widget.currentIndex);
    _previousAlignmentX = _currentAlignmentX;

    _motionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );

    _plusTapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _buildAnimations(_currentAlignmentX, _currentAlignmentX);
  }

  @override
  void didUpdateWidget(covariant LiquidGlassBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      final newAlignmentX = _getAlignmentForIndex(widget.currentIndex);
      _previousAlignmentX = _currentAlignmentX;
      _currentAlignmentX = newAlignmentX;

      _buildAnimations(_previousAlignmentX, _currentAlignmentX);
      _motionController.forward(from: 0.0);
    }
  }

  void _buildAnimations(double fromX, double toX) {
    _alignmentAnimation = Tween<double>(begin: fromX, end: toX).animate(
      CurvedAnimation(
        parent: _motionController,
        curve: Curves.easeOutBack,
      ),
    );

    _stretchAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.28)
            .chain(CurveTween(curve: Curves.easeOutQuad)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.28, end: 0.92)
            .chain(CurveTween(curve: Curves.easeInOutQuad)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.92, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 20,
      ),
    ]).animate(_motionController);
  }

  double _getAlignmentForIndex(int index) {
    // 5 slots: Tab 0 (-1.0), Tab 1 (-0.5), Center Plus (0.0), Tab 2 (0.5), Tab 3 (1.0)
    return switch (index) {
      0 => -1.0,
      1 => -0.5,
      2 => 0.5,
      3 => 1.0,
      _ => -1.0,
    };
  }

  @override
  void dispose() {
    _motionController.dispose();
    _plusTapController.dispose();
    super.dispose();
  }

  void _handlePlusTap() {
    HapticFeedback.mediumImpact();
    _plusTapController.forward(from: 0.0);
    widget.onReportTap();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    return RepaintBoundary(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16.w,
            0,
            16.w,
            NavBarClearance.barMargin,
          ),
          child: Container(
            height: NavBarClearance.barHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(34.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.38 : 0.08),
                  blurRadius: 28.r,
                  offset: Offset(0, 10.h),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
                  blurRadius: 8.r,
                  offset: Offset(0, 2.h),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(34.r),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(34.r),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              const Color(0xFF1E2230).withValues(alpha: 0.25),
                              const Color(0xFF131722).withValues(alpha: 0.10),
                            ]
                          : [
                              Colors.white.withValues(alpha: 0.08),
                              Colors.white.withValues(alpha: 0.02),
                            ],
                    ),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.16)
                          : Colors.white.withValues(alpha: 0.45),
                      width: 1.0,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Active Glass Loupe lens that slides and bounces
                      AnimatedBuilder(
                        animation: _motionController,
                        builder: (context, _) {
                          final currentX = _alignmentAnimation.value;
                          final stretch = _stretchAnimation.value;

                          return Align(
                            alignment: AlignmentDirectional(currentX, 0),
                            child: FractionallySizedBox(
                              widthFactor: 0.20 * stretch,
                              heightFactor: 0.99 / math.sqrt(stretch),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.w,
                                  vertical: 2.h,
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(22.r),
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: isDark
                                          ? [
                                              Colors.white.withValues(alpha: 0.18),
                                              Colors.white.withValues(alpha: 0.08),
                                            ]
                                          : [
                                              theme.colorScheme.primary.withValues(alpha: 0.14),
                                              theme.colorScheme.primary.withValues(alpha: 0.06),
                                            ],
                                    ),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.32)
                                          : theme.colorScheme.primary.withValues(alpha: 0.28),
                                      width: 1.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: (isDark ? Colors.black : theme.colorScheme.primary)
                                            .withValues(alpha: isDark ? 0.22 : 0.12),
                                        blurRadius: 10.r,
                                        offset: Offset(0, 2.h),
                                      ),
                                    ],
                                  ),
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Padding(
                                      padding: EdgeInsets.only(bottom: 3.h),
                                      child: Container(
                                        width: 5.r,
                                        height: 5.r,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: theme.colorScheme.primary,
                                          boxShadow: [
                                            BoxShadow(
                                              color: theme.colorScheme.primary.withValues(alpha: 0.8),
                                              blurRadius: 5.r,
                                              spreadRadius: 1.r,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      // 5 Interactive slots
                      Row(
                        children: [
                          // Tab 0: Home
                          Expanded(
                            child: _NavBarItem(
                              icon: Icons.home_rounded,
                              label: l10n.navHome,
                              isSelected: widget.currentIndex == 0,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                widget.onTap(0);
                              },
                            ),
                          ),

                          // Tab 1: Explore
                          Expanded(
                            child: _NavBarItem(
                              icon: Icons.explore_rounded,
                              label: l10n.navExplore,
                              isSelected: widget.currentIndex == 1,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                widget.onTap(1);
                              },
                            ),
                          ),

                          // Center Slot: Report Button with Plus '+' Icon
                          Expanded(
                            child: _CenterReportPlusButton(
                              label: l10n.navReport,
                              tapAnimation: _plusTapController,
                              onTap: _handlePlusTap,
                            ),
                          ),

                          // Tab 2: Messages (dynamic unread count)
                          Expanded(
                            child: _NavBarItem(
                              icon: Icons.wechat_outlined,
                              label: l10n.navMessages,
                              isSelected: widget.currentIndex == 2,
                              badgeCount: widget.unreadMessagesCount > 0
                                  ? widget.unreadMessagesCount
                                  : null,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                widget.onTap(2);
                              },
                            ),
                          ),

                          // Tab 3: Profile
                          Expanded(
                            child: _NavBarItem(
                              icon: Icons.person_rounded,
                              label: l10n.navProfile,
                              isSelected: widget.currentIndex == 3,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                widget.onTap(3);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.badgeCount,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final onSurfaceVariant = theme.colorScheme.onSurfaceVariant;

    final color = isSelected ? primary : onSurfaceVariant.withValues(alpha: 0.65);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24.r),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedSlide(
                    offset: isSelected ? const Offset(0, -0.08) : Offset.zero,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutBack,
                    child: AnimatedScale(
                      scale: isSelected ? 1.15 : 1.0,
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutBack,
                      child: Icon(
                        icon,
                        color: color,
                        size: 24.r,
                      ),
                    ),
                  ),
                  if (badgeCount != null && badgeCount! > 0)
                    Positioned(
                      top: -2.h,
                      right: -6.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 5.w,
                          vertical: 1.5.h,
                        ),
                        decoration: BoxDecoration(
                          color: primary,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: theme.colorScheme.surface,
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: primary.withValues(alpha: 0.35),
                              blurRadius: 4,
                              offset: const Offset(0, 1.5),
                            ),
                          ],
                        ),
                        constraints: BoxConstraints(
                          minWidth: 16.r,
                          minHeight: 16.r,
                        ),
                        child: Center(
                          child: Text(
                            badgeCount! > 99 ? '99+' : '$badgeCount',
                            style: TextStyle(
                              color: theme.colorScheme.onPrimary,
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w700,
                              height: 1.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 2.h),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      color: color,
                      fontSize: 10.5.sp,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      letterSpacing: 0.1,
                      height: 1.1,
                    ),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterReportPlusButton extends StatelessWidget {
  const _CenterReportPlusButton({
    required this.label,
    required this.tapAnimation,
    required this.onTap,
  });

  final String label;
  final Animation<double> tapAnimation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24.r),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: tapAnimation,
                builder: (context, _) {
                  final tapScale = 1.0 - (tapAnimation.value * 0.10);

                  return Transform.scale(
                    scale: tapScale,
                    child: Container(
                      width: 40.r,
                      height: 40.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF3B66FF),
                            Color(0xFF1D4ED8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2563EB).withValues(
                              alpha: isDark ? 0.45 : 0.35,
                            ),
                            blurRadius: 12.r,
                            offset: Offset(0, 3.h),
                          ),
                        ],
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.50),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.add_rounded, // Plus '+' icon as requested
                          color: Colors.white,
                          size: 24.r,
                        ),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 2.h),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
