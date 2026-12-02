import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' as intl;

import 'package:found_it/core/localization/app_localizations.dart';
import 'package:found_it/core/models/report_type.dart';
import 'package:found_it/core/router/app_routes.dart';
import 'package:found_it/core/router/safe_navigation.dart';
import 'package:found_it/core/theme/app_theme.dart';
import 'package:found_it/core/utils/nav_bar_clearance.dart';
import 'package:found_it/core/widgets/app_button.dart';
import 'package:found_it/core/widgets/app_error_view.dart';
import 'package:found_it/core/widgets/app_shimmer.dart';
import 'package:found_it/core/widgets/app_staggered.dart';
import 'package:found_it/core/widgets/report_card.dart';
import 'package:found_it/features/explore/domain/report_entity.dart';
import 'package:found_it/features/explore/view/cubit/search_cubit.dart';
import 'package:found_it/features/explore/view/cubit/search_state.dart';
import 'package:found_it/features/explore/view/ui/widgets/active_filter_chip.dart';
import 'package:found_it/features/smart_search/view/widgets/smart_search_entry_card.dart';

/// Explore screen (Figma P19 / P52).
///
/// Everything comes from `SearchCubit`: the city, the filter data and the
/// results of `search_reports`.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Keep the areas sorted for the active locale.
    final lang = Localizations.localeOf(context).languageCode == 'ar'
        ? 'ar'
        : 'en';
    unawaited(context.read<SearchCubit>().setLocale(lang));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      // Explore is a bottom-nav tab (nothing to go back to), so no back button.
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: AppSizes.pagePadding.w,
        title: Text(
          l10n.exploreTitle,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 22.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: BlocListener<SearchCubit, SearchState>(
        listenWhen: (previous, current) => previous.query != current.query,
        listener: (context, state) {
          if (_searchController.text == state.query) return;
          _searchController.value = TextEditingValue(
            text: state.query,
            selection: TextSelection.collapsed(offset: state.query.length),
          );
        },
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSizes.pagePadding.w,
            8.h,
            AppSizes.pagePadding.w,
            0,
          ),
          child: BlocBuilder<SearchCubit, SearchState>(
            builder: (context, state) {
              final chips = _buildChips(context, state, l10n);
              final hasSearchOrFilters = _hasActiveSearch(state);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: context.read<SearchCubit>().onQueryChanged,
                    textInputAction: TextInputAction.search,
                    style: TextStyle(fontSize: 16.sp, color: colors.onSurface),
                    decoration: InputDecoration(
                      hintText: l10n.searchHint,
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 20.r,
                        color: colors.onSurfaceVariant,
                      ),
                      suffixIcon: state.query.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                context.read<SearchCubit>().onQueryChanged('');
                              },
                              icon: Icon(
                                Icons.close_rounded,
                                size: 18.r,
                                color: colors.onSurfaceVariant,
                              ),
                            )
                          : null,
                    ),
                  ),
                  if (hasSearchOrFilters) ...[
                    // AI Smart Search compact card while browsing filtered results
                    SizedBox(height: 12.h),
                    const SmartSearchEntryCard(),
                  ],
                  if (chips.isNotEmpty) ...[
                    SizedBox(height: 14.h),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < chips.length; i++) ...[
                            if (i > 0) SizedBox(width: 8.w),
                            chips[i],
                          ],
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: 16.h),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: _buildBody(context, state, l10n),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _pickDiscoveryDate({required bool isStart}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1),
    );
    if (picked == null || !mounted) return;

    final formatted = _formatDate(picked);
    await context.read<SearchCubit>().applyFilters(
      dateFrom: isStart ? formatted : null,
      dateTo: isStart ? null : formatted,
    );
  }

  bool _hasActiveSearch(SearchState state) =>
      state.query.trim().isNotEmpty || state.hasActiveFilters;

  Widget _buildBody(
    BuildContext context,
    SearchState state,
    AppLocalizations l10n,
  ) {
    switch (state.status) {
      case SearchStatus.initial:
      case SearchStatus.loading:
        return AppShimmerList(
          key: const ValueKey('explore_loading'),
          itemCount: 4,
          padding: EdgeInsets.zero,
          bottomSpacing: NavBarClearance.of(context),
        );
      case SearchStatus.failure:
        return AppErrorView(
          key: const ValueKey('explore_error'),
          title: l10n.searchFailedTitle,
          message: l10n.searchFailedMessage,
          onRetry: context.read<SearchCubit>().retry,
        );
      case SearchStatus.empty:
        if (!_hasActiveSearch(state)) {
          return _ExploreDiscoveryView(
            key: const ValueKey('explore_discovery'),
            l10n: l10n,
            state: state,
            onCategoryTap: (id) =>
                context.read<SearchCubit>().applyFilters(categoryIds: [id]),
            onAreaTap: (id) =>
                context.read<SearchCubit>().applyFilters(areaIds: [id]),
            onPickDate: _pickDiscoveryDate,
          );
        }
        return _EmptyView(
          key: const ValueKey('explore_empty'),
          l10n: l10n,
          onClearFilters: context.read<SearchCubit>().resetFilters,
        );
      case SearchStatus.success:
        if (!_hasActiveSearch(state)) {
          return _ExploreDiscoveryView(
            key: const ValueKey('explore_discovery'),
            l10n: l10n,
            state: state,
            onCategoryTap: (id) =>
                context.read<SearchCubit>().applyFilters(categoryIds: [id]),
            onAreaTap: (id) =>
                context.read<SearchCubit>().applyFilters(areaIds: [id]),
            onPickDate: _pickDiscoveryDate,
          );
        }
        return _buildResults(context, state, l10n);
    }
  }

  Widget _buildResults(
    BuildContext context,
    SearchState state,
    AppLocalizations l10n,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${l10n.activeReportsCount(state.results.length)}'
          '  ·  ${l10n.mostRecentFirst}',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 12.h),
        Expanded(
          child: ListView.separated(
            padding: NavBarClearance.padding(context),
            itemCount: state.results.length,
            separatorBuilder: (_, _) => SizedBox(height: 12.h),
            itemBuilder: (context, index) =>
                _buildCard(state.results[index], l10n).staggered(index),
          ),
        ),
      ],
    );
  }

  Widget _buildCard(ReportEntity report, AppLocalizations l10n) {
    return ReportCard(
      title: report.title,
      type: report.type,
      status: report.status,
      areaName: report.areaName(l10n.localeName),
      cityName: report.cityName(l10n.localeName),
      date: report.itemDate,
      imageUrl: report.primaryImageUrl,
      onTap: () => context.pushOnce(AppRoutes.reportDetailsPath(report.id)),
    );
  }

  List<Widget> _buildChips(
    BuildContext context,
    SearchState state,
    AppLocalizations l10n,
  ) {
    final cubit = context.read<SearchCubit>();
    final chips = <Widget>[];

    final type = state.type;
    if (type != null) {
      chips.add(
        ActiveFilterChip(
          label: type == ReportType.lost ? l10n.typeLost : l10n.typeFound,
          isPrimary: true,
          onRemove: cubit.clearTypeFilter,
        ),
      );
    }

    for (final categoryId in state.categoryIds) {
      final category = _categoryOption(state, categoryId);
      if (category == null) continue;
      chips.add(
        ActiveFilterChip(
          label: category.name(l10n.localeName),
          isPrimary: true,
          onRemove: () => cubit.removeCategoryFilter(categoryId),
        ),
      );
    }

    for (final areaId in state.areaIds) {
      final area = _areaOption(state, areaId);
      if (area == null) continue;
      chips.add(
        ActiveFilterChip(
          label: area.name(l10n.localeName),
          onRemove: () => cubit.removeAreaFilter(areaId),
        ),
      );
    }

    if (state.dateFrom != null || state.dateTo != null) {
      final format = intl.DateFormat.MMMd(l10n.localeName);
      final parts = <String>[];
      final from = _parseDate(state.dateFrom);
      final to = _parseDate(state.dateTo);
      if (from != null) parts.add(l10n.dateFromValue(format.format(from)));
      if (to != null) parts.add(l10n.dateUntilValue(format.format(to)));
      chips.add(
        ActiveFilterChip(
          label: parts.join(' · '),
          onRemove: cubit.clearDateFilter,
        ),
      );
    }

    final cityName = state.cityName(l10n.localeName);
    if (cityName.isNotEmpty) {
      chips.add(ActiveFilterChip(label: cityName));
    }

    return chips;
  }

  CategoryOption? _categoryOption(SearchState state, String id) {
    for (final category in state.categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  AreaOption? _areaOption(SearchState state, String id) {
    for (final area in state.areas) {
      if (area.id == id) return area;
    }
    return null;
  }

  static DateTime? _parseDate(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  static String? _formatDate(DateTime? value) {
    if (value == null) return null;
    return value.toIso8601String().split('T').first;
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({super.key, required this.l10n, required this.onClearFilters});

  final AppLocalizations l10n;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 56.r,
              color: colors.onSurfaceVariant,
            ),
            SizedBox(height: 16.h),
            Text(
              l10n.emptySearchTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              l10n.emptySearchMessage,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14.sp),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: 180.w,
              child: AppButton(
                label: l10n.clearFilters,
                variant: AppButtonVariant.outlined,
                onPressed: onClearFilters,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExploreDiscoveryView extends StatelessWidget {
  const _ExploreDiscoveryView({
    super.key,
    required this.l10n,
    required this.state,
    required this.onCategoryTap,
    required this.onAreaTap,
    required this.onPickDate,
  });

  final AppLocalizations l10n;
  final SearchState state;
  final ValueChanged<String> onCategoryTap;
  final ValueChanged<String> onAreaTap;
  final Future<void> Function({required bool isStart}) onPickDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final locale = l10n.localeName;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: NavBarClearance.padding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LuxurySmartSearchHeroCard(l10n: l10n)
              .animate()
              .fadeIn(duration: 420.ms, curve: Curves.easeOutCubic)
              .slideY(begin: -0.05, end: 0, curve: Curves.easeOutCubic)
              .shimmer(
                delay: 350.ms,
                duration: 900.ms,
                color: Colors.white.withValues(alpha: 0.14),
              ),
          SizedBox(height: 18.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: isDark ? colors.surfaceContainerLowest : colors.surface,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: colors.outline.withValues(alpha: isDark ? 0.65 : 0.8),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.04),
                  blurRadius: 16.r,
                  offset: Offset(0, 4.h),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.filter_list_rounded,
                      size: 18.r,
                      color: colors.primary,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        l10n.filtersTitle,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                if (state.categories.isNotEmpty) ...[
                  SizedBox(height: 14.h),
                  _SectionHeader(
                    icon: Icons.category_outlined,
                    title: l10n.categoryLabel,
                  ),
                  SizedBox(height: 8.h),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < state.categories.length; i++) ...[
                          if (i > 0) SizedBox(width: 8.w),
                          _QuickFilterPill(
                            key: ValueKey(
                              'explore_category_${state.categories[i].id}',
                            ),
                            icon: Icons.category_outlined,
                            label: state.categories[i].name(locale),
                            accent: colors.primary,
                            onTap: () => onCategoryTap(state.categories[i].id),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (state.areas.isNotEmpty) ...[
                  SizedBox(height: 14.h),
                  _SectionHeader(
                    icon: Icons.location_on_outlined,
                    title: l10n.areaLabel,
                  ),
                  SizedBox(height: 8.h),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < state.areas.length; i++) ...[
                          if (i > 0) SizedBox(width: 8.w),
                          _QuickFilterPill(
                            key: ValueKey('explore_area_${state.areas[i].id}'),
                            icon: Icons.location_on_outlined,
                            label: state.areas[i].name(locale),
                            accent: colors.primary,
                            onTap: () => onAreaTap(state.areas[i].id),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 14.h),
                _SectionHeader(
                  icon: Icons.calendar_today_outlined,
                  title: l10n.dateRangeLabel,
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Expanded(
                      child: _DatePillButton(
                        key: const ValueKey('explore_date_from'),
                        label: l10n.startDate,
                        onTap: () => onPickDate(isStart: true),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _DatePillButton(
                        key: const ValueKey('explore_date_to'),
                        label: l10n.endDate,
                        onTap: () => onPickDate(isStart: false),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 160.ms, duration: 380.ms)
              .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(
                alpha: isDark ? 0.35 : 0.55,
              ),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: colors.outline.withValues(alpha: 0.6),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 18.r,
                  color: colors.primary,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    l10n.smartSearchAiNote,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: colors.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 260.ms, duration: 360.ms)
              .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, size: 14.r, color: colors.onSurfaceVariant),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _DatePillButton extends StatelessWidget {
  const _DatePillButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colors.outline.withValues(alpha: 0.7)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14.r,
                color: colors.primary,
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w500,
                    color: colors.onSurface,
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

class _LuxurySmartSearchHeroCard extends StatefulWidget {
  const _LuxurySmartSearchHeroCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  State<_LuxurySmartSearchHeroCard> createState() =>
      _LuxurySmartSearchHeroCardState();
}

class _LuxurySmartSearchHeroCardState
    extends State<_LuxurySmartSearchHeroCard> {
  bool _isPressed = false;

  void _openSmartSearch() {
    HapticFeedback.lightImpact();
    context.pushOnce(AppRoutes.smartSearch);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = widget.l10n;

    return GestureDetector(
      key: const ValueKey('smart_search_entry'),
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _openSmartSearch();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutQuad,
        child: Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24.r),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [
                      Color(0xFF1E3A8A),
                      Color(0xFF1E40AF),
                      Color(0xFF172554),
                    ]
                  : const [
                      Color(0xFF3B82F6),
                      Color(0xFF2563EB),
                      Color(0xFF1D4ED8),
                    ],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2563EB).withValues(
                  alpha: isDark ? 0.36 : 0.28,
                ),
                blurRadius: 24.r,
                offset: Offset(0, 10.h),
              ),
            ],
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
              width: 1.2,
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              PositionedDirectional(
                end: -24.w,
                bottom: -32.h,
                child: Container(
                  width: 120.r,
                  height: 120.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                ),
              ),
              PositionedDirectional(
                end: 44.w,
                top: -28.h,
                child: Container(
                  width: 72.r,
                  height: 72.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14.r),
                          color: Colors.white.withValues(alpha: 0.20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              color: Colors.white,
                              size: 13.r,
                            ),
                            SizedBox(width: 5.w),
                            Flexible(
                              child: Text(
                                l10n.smartSearchTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 42.r,
                        height: 42.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.30),
                            width: 1.0,
                          ),
                        ),
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.white,
                          size: 22.r,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    l10n.smartSearchEntryTitle,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    l10n.smartSearchIntro,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 13.sp,
                      height: 1.45,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 12.r,
                          offset: Offset(0, 4.h),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 16.r,
                          color: const Color(0xFF1D4ED8),
                        ),
                        SizedBox(width: 6.w),
                        Flexible(
                          child: Text(
                            l10n.smartSearchButton,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: const Color(0xFF1D4ED8),
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 15.r,
                          color: const Color(0xFF1D4ED8),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickFilterPill extends StatelessWidget {
  const _QuickFilterPill({
    super.key,
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: accent.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: accent.withValues(alpha: 0.28)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16.r, color: accent),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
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
