import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;

import 'package:found_it/core/localization/app_localizations.dart';
import 'package:found_it/core/models/report_type.dart';
import 'package:found_it/core/router/app_routes.dart';
import 'package:found_it/core/router/safe_navigation.dart';
import 'package:found_it/core/widgets/app_button.dart';
import 'package:found_it/core/widgets/app_error_view.dart';
import 'package:found_it/core/widgets/app_shimmer.dart';
import 'package:found_it/core/widgets/app_staggered.dart';
import 'package:found_it/core/widgets/app_text_field.dart';
import 'package:found_it/core/widgets/report_card.dart';
import 'package:found_it/features/explore/view/ui/widgets/active_filter_chip.dart';
import 'package:found_it/features/reports/domain/entities/create_report_prefill.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_entities.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_failure.dart';
import 'package:found_it/features/smart_search/view/cubit/smart_search_cubit.dart';
import 'package:found_it/features/smart_search/view/cubit/smart_search_state.dart';

/// AI Smart Search (Story #7) - `/smart-search`.
///
/// The user describes what happened in their own words; the AI turns it into
/// filter chips + results, may ask one short question, and offers to create
/// the report from the description.
class SmartSearchScreen extends StatefulWidget {
  const SmartSearchScreen({super.key});

  @override
  State<SmartSearchScreen> createState() => _SmartSearchScreenState();
}

class _SmartSearchScreenState extends State<SmartSearchScreen> {
  final _description = TextEditingController();
  final _answer = TextEditingController();
  bool _showTooShort = false;

  @override
  void dispose() {
    _description.dispose();
    _answer.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _description.text.trim();
    if (text.length < SmartSearchCubit.minTextLength) {
      setState(() => _showTooShort = true);
      return;
    }
    setState(() => _showTooShort = false);
    FocusScope.of(context).unfocus();
    context.read<SmartSearchCubit>().submit(text);
  }

  void _sendAnswer() {
    final answer = _answer.text.trim();
    if (answer.isEmpty) return;
    FocusScope.of(context).unfocus();
    _answer.clear();
    context.read<SmartSearchCubit>().answerQuestion(answer);
  }

  void _startOver() {
    _answer.clear();
    context.read<SmartSearchCubit>().startOver();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<SmartSearchCubit, SmartSearchState>(
      listenWhen: (previous, current) =>
          current.status == SmartSearchStatus.results &&
          current.failure != null &&
          previous.failure != current.failure,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.smartSearchEditFailed)),
        );
        context.read<SmartSearchCubit>().clearFailure();
      },
      builder: (context, state) {
        final hasResult = state.result != null &&
            (state.status == SmartSearchStatus.results ||
                state.status == SmartSearchStatus.refining);

        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome_rounded, size: 20.r),
                SizedBox(width: 8.w),
                Text(l10n.smartSearchTitle),
              ],
            ),
          ),
          body: SafeArea(
            child: hasResult
                ? _ResultsView(
                    state: state,
                    answerController: _answer,
                    onSendAnswer: _sendAnswer,
                    onNewSearch: _startOver,
                  )
                : _DescribeView(
                    state: state,
                    controller: _description,
                    showTooShort: _showTooShort,
                    onSubmit: _submit,
                  ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Step 1: the description
// ---------------------------------------------------------------------------
class _DescribeView extends StatelessWidget {
  const _DescribeView({
    required this.state,
    required this.controller,
    required this.showTooShort,
    required this.onSubmit,
  });

  final SmartSearchState state;
  final TextEditingController controller;
  final bool showTooShort;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final analyzing = state.status == SmartSearchStatus.analyzing;

    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
      children: [
        Text(
          l10n.smartSearchHeadline,
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w800, color: colors.onSurface),
        ),
        SizedBox(height: 6.h),
        Text(
          l10n.smartSearchIntro,
          style: TextStyle(fontSize: 13.sp, color: colors.onSurfaceVariant, height: 1.4),
        ),
        SizedBox(height: 16.h),
        AppTextField(
          key: const ValueKey('smart_search_description'),
          label: l10n.smartSearchTitle,
          hint: l10n.smartSearchHint,
          controller: controller,
          enabled: !analyzing,
          minLines: 5,
          maxLines: 8,
          maxLength: SmartSearchCubit.maxTextLength,
          keyboardType: TextInputType.multiline,
          errorText: showTooShort ? l10n.smartSearchTooShort : null,
        ),
        SizedBox(height: 8.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lock_outline_rounded, size: 15.r, color: colors.onSurfaceVariant),
            SizedBox(width: 6.w),
            Expanded(
              child: Text(
                l10n.smartSearchAiNote,
                style: TextStyle(fontSize: 11.5.sp, color: colors.onSurfaceVariant, height: 1.35),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        AppButton(
          key: const ValueKey('smart_search_submit'),
          label: l10n.smartSearchButton,
          isLoading: analyzing,
          onPressed: analyzing ? null : onSubmit,
        ),
        if (analyzing) ...[
          SizedBox(height: 20.h),
          Text(
            l10n.smartSearchAnalyzing,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.sp, color: colors.onSurfaceVariant),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            height: 320.h,
            child: AppShimmerList(itemCount: 3, padding: EdgeInsets.zero),
          ),
        ],
        if (state.status == SmartSearchStatus.failure && state.failure != null) ...[
          SizedBox(height: 20.h),
          _FailureView(failure: state.failure!),
        ],
      ],
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView({required this.failure});

  final SmartSearchFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SmartSearchCubit>();

    if (failure.type == SmartSearchFailureType.dailyLimit) {
      return Column(
        key: const ValueKey('smart_search_daily_limit'),
        children: [
          AppErrorView(
            compact: true,
            icon: Icons.hourglass_bottom_rounded,
            title: l10n.smartSearchDailyLimitTitle,
            message: l10n.smartSearchDailyLimit,
          ),
          AppButton(
            label: l10n.smartSearchUseNormalSearch,
            variant: AppButtonVariant.outlined,
            onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.explore),
          ),
        ],
      );
    }

    final message = switch (failure.type) {
      SmartSearchFailureType.aiUnavailable => l10n.smartSearchAiUnavailable,
      SmartSearchFailureType.network => l10n.connectionErrorMessage,
      SmartSearchFailureType.unauthorized => l10n.smartSearchSessionExpired,
      SmartSearchFailureType.badRequest => l10n.smartSearchTooShort,
      _ => l10n.smartSearchAiUnavailable,
    };

    return AppErrorView(
      key: const ValueKey('smart_search_failure'),
      compact: true,
      message: message,
      onRetry: failure.isRetryable ? cubit.retry : null,
    );
  }
}

// ---------------------------------------------------------------------------
// Step 2: what we understood + results
// ---------------------------------------------------------------------------
class _ResultsView extends StatelessWidget {
  const _ResultsView({
    required this.state,
    required this.answerController,
    required this.onSendAnswer,
    required this.onNewSearch,
  });

  final SmartSearchState state;
  final TextEditingController answerController;
  final VoidCallback onSendAnswer;
  final VoidCallback onNewSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final result = state.result!;
    final refining = state.status == SmartSearchStatus.refining;
    final question = state.pendingQuestion;

    return ListView(
      key: const ValueKey('smart_search_results'),
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
      children: [
        _DescriptionSummary(text: state.text, onNewSearch: onNewSearch),
        if (question != null) ...[
          SizedBox(height: 12.h),
          _FollowUpCard(
            question: question,
            controller: answerController,
            onSend: onSendAnswer,
            onSkip: context.read<SmartSearchCubit>().skipQuestion,
          ),
        ],
        SizedBox(height: 16.h),
        Text(
          l10n.smartSearchUnderstood,
          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700, color: colors.onSurface),
        ),
        SizedBox(height: 8.h),
        _FilterChips(state: state),
        if (result.remainingToday != null) ...[
          SizedBox(height: 8.h),
          Text(
            l10n.smartSearchRemaining(result.remainingToday!),
            style: TextStyle(fontSize: 11.5.sp, color: colors.onSurfaceVariant),
          ),
        ],
        SizedBox(height: 18.h),
        Text(
          l10n.smartSearchResults(result.results.length),
          key: const ValueKey('smart_search_count'),
          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700, color: colors.onSurface),
        ),
        SizedBox(height: 10.h),
        if (refining)
          SizedBox(height: 300.h, child: AppShimmerList(itemCount: 3, padding: EdgeInsets.zero))
        else if (result.results.isEmpty)
          Text(
            l10n.smartSearchNoResultsSubtitle,
            style: TextStyle(fontSize: 13.sp, color: colors.onSurfaceVariant, height: 1.4),
          )
        else
          for (var i = 0; i < result.results.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: ReportCard(
                title: result.results[i].title,
                type: result.results[i].type,
                status: result.results[i].status,
                areaName: result.results[i].areaName(l10n.localeName),
                cityName: result.results[i].cityName(l10n.localeName),
                date: result.results[i].itemDate,
                imageUrl: result.results[i].primaryImageUrl,
                onTap: () => context.pushOnce(AppRoutes.reportDetailsPath(result.results[i].id)),
              ).staggered(i),
            ),
        SizedBox(height: 8.h),
        _ReportItCard(draft: result.draft),
      ],
    );
  }
}

class _DescriptionSummary extends StatelessWidget {
  const _DescriptionSummary({required this.text, required this.onNewSearch});

  final String text;
  final VoidCallback onNewSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13.sp, color: colors.onSurface, height: 1.4),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              key: const ValueKey('smart_search_new'),
              onPressed: onNewSearch,
              icon: Icon(Icons.edit_note_rounded, size: 18.r),
              label: Text(l10n.smartSearchNewSearch),
            ),
          ),
        ],
      ),
    );
  }
}

class _FollowUpCard extends StatelessWidget {
  const _FollowUpCard({
    required this.question,
    required this.controller,
    required this.onSend,
    required this.onSkip,
  });

  final String question;
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Container(
      key: const ValueKey('smart_search_follow_up'),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.08),
        border: Border.all(color: colors.primary.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 16.r, color: colors.primary),
              SizedBox(width: 6.w),
              Text(
                l10n.smartSearchFollowUpTitle,
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: colors.primary),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            question,
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: colors.onSurface),
          ),
          SizedBox(height: 10.h),
          AppTextField(
            key: const ValueKey('smart_search_answer'),
            label: l10n.smartSearchAnswerHint,
            controller: controller,
            maxLength: 300,
            textInputAction: TextInputAction.send,
            onFieldSubmitted: (_) => onSend(),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.smartSearchSkip,
                  variant: AppButtonVariant.outlined,
                  onPressed: onSkip,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: AppButton(
                  key: const ValueKey('smart_search_send_answer'),
                  label: l10n.smartSearchAnswer,
                  onPressed: onSend,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.state});

  final SmartSearchState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SmartSearchCubit>();
    final filters = state.result!.filters;
    final busy = state.isBusy;
    final lang = l10n.localeName;

    final chips = <Widget>[
      if (filters.searchType != null)
        ActiveFilterChip(
          label: filters.searchType == ReportType.found
              ? l10n.smartSearchShowingFound
              : l10n.smartSearchShowingLost,
          isPrimary: true,
        ),
      if (state.categoryById(filters.categoryId) case final category?)
        ActiveFilterChip(
          key: const ValueKey('smart_chip_category'),
          label: category.name(lang),
          onRemove: busy ? null : cubit.removeCategory,
        ),
      for (final areaId in filters.areaIds)
        if (state.areaById(areaId) case final area?)
          ActiveFilterChip(
            key: ValueKey('smart_chip_area_$areaId'),
            label: area.name(lang),
            onRemove: busy ? null : () => cubit.removeArea(areaId),
          ),
      if (_dateLabel(filters, lang) case final date?)
        ActiveFilterChip(
          key: const ValueKey('smart_chip_date'),
          label: date,
          onRemove: busy ? null : cubit.removeDate,
        ),
    ];

    return Wrap(spacing: 8.w, runSpacing: 8.h, children: chips);
  }

  static String? _dateLabel(SmartSearchFilters f, String lang) {
    final from = DateTime.tryParse(f.dateFrom ?? '');
    final to = DateTime.tryParse(f.dateTo ?? '');
    if (from == null && to == null) return null;
    final format = intl.DateFormat.MMMd(lang);
    if (from == null || to == null || from == to) return format.format(from ?? to!);
    return '${format.format(from)} – ${format.format(to)}';
  }
}

class _ReportItCard extends StatelessWidget {
  const _ReportItCard({required this.draft});

  final SmartReportDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final isLost = draft.type == ReportType.lost;

    return Material(
      color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        key: const ValueKey('smart_search_report_it'),
        borderRadius: BorderRadius.circular(16.r),
        // Opens Create Report filled in from what the AI understood.
        onTap: () => context.pushOnce(
          AppRoutes.createReport,
          extra: draft.toCreateReportPrefill(),
        ),
        child: Padding(
          padding: EdgeInsets.all(14.r),
          child: Row(
            children: [
              Icon(
                isLost ? Icons.search_off_rounded : Icons.volunteer_activism_rounded,
                size: 26.r,
                color: colors.primary,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isLost ? l10n.smartSearchReportLostTitle : l10n.smartSearchReportFoundTitle,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      l10n.smartSearchReportSubtitle,
                      style: TextStyle(fontSize: 12.sp, color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 14.r, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

extension on SmartReportDraft {
  /// The city is not passed: Create Report always uses the user's city.
  CreateReportPrefill toCreateReportPrefill() => CreateReportPrefill(
    isLost: type == ReportType.lost,
    title: title,
    description: description,
    privateDetails: privateDetails,
    categoryId: categoryId,
    areaId: areaId,
    itemDate: DateTime.tryParse(itemDate),
  );
}
