import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:found_it/core/constants/app_limits.dart';
import 'package:found_it/core/localization/app_localizations.dart';
import 'package:found_it/core/router/app_routes.dart';
import 'package:found_it/core/widgets/app_button.dart';
import 'package:found_it/core/widgets/app_text_field.dart';
import 'package:found_it/core/widgets/error_banner.dart';
import 'package:found_it/features/reports/domain/entities/create_report_prefill.dart';
import 'package:found_it/features/reports/domain/entities/report_failure.dart';
import 'package:found_it/features/reports/domain/entities/report_field_error.dart';
import 'package:found_it/features/reports/view/cubit/create_report_cubit.dart';
import 'package:found_it/features/reports/view/cubit/create_report_state.dart';
import 'package:found_it/features/reports/view/ui/widgets/category_selector_field.dart';
import 'package:found_it/features/reports/view/ui/widgets/date_picker_field.dart';
import 'package:found_it/features/reports/view/ui/widgets/district_selector_field.dart';
import 'package:found_it/features/reports/view/ui/widgets/photo_uploader_widget.dart';
import 'package:found_it/features/reports/view/ui/widgets/report_type_toggle.dart';
import 'package:found_it/features/reports/view/ui/widgets/verification_questions_form.dart';

class CreateReportScreen extends StatefulWidget {
  const CreateReportScreen({super.key, this.prefill});

  /// Opens the form already filled in (AI Smart Search "Report it").
  final CreateReportPrefill? prefill;

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _privateDetailsController = TextEditingController();
  late final DateTime _initialDate;

  @override
  void initState() {
    super.initState();
    _initialDate = DateTime.now();
    // The title follows the cubit state; these two fields don't, so they
    // get the prefilled text here.
    final prefill = widget.prefill?.normalized();
    if (prefill != null) {
      _descriptionController.text = prefill.description;
      _privateDetailsController.text = prefill.privateDetails;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final lang = Localizations.localeOf(context).languageCode;
        context.read<CreateReportCubit>().loadInitialData(
          lang: lang,
          prefill: widget.prefill,
        );
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _privateDetailsController.dispose();
    super.dispose();
  }

  bool _isFormDirty(CreateReportState state) {
    if (state is CreateReportSuccess || state is! CreateReportFormState) {
      return false;
    }

    final hasQuestionText = state.questions.any(
      (q) =>
          q.question.isNotEmpty ||
          q.correct.isNotEmpty ||
          q.wrong.any((w) => w.isNotEmpty),
    );

    return !state.isLost ||
        state.title.isNotEmpty ||
        (state.description?.isNotEmpty ?? false) ||
        (state.categoryId?.isNotEmpty ?? false) ||
        (state.areaId?.isNotEmpty ?? false) ||
        !DateUtils.isSameDay(state.date, _initialDate) ||
        state.photos.isNotEmpty ||
        (state.privateDetails?.isNotEmpty ?? false) ||
        hasQuestionText;
  }

  void _navigateBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  Future<bool> _showDiscardDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.discardReportTitle),
        content: Text(l10n.discardReportMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.keepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: colors.error),
            child: Text(l10n.discard),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _onClose(bool isDirty) async {
    if (!isDirty) {
      _navigateBack();
      return;
    }

    final shouldDiscard = await _showDiscardDialog(context);
    if (shouldDiscard && mounted) {
      _navigateBack();
    }
  }

  String? _mapTitleError(ReportFieldError? error, AppLocalizations l10n) {
    if (error == null) return null;
    switch (error) {
      case ReportFieldError.required:
        return l10n.fieldRequired;
      case ReportFieldError.tooShort:
        return l10n.titleTooShort;
      case ReportFieldError.tooLong:
        return l10n.titleTooLong;
    }
  }

  String _mapFailureTitle(ReportFailureType type, AppLocalizations l10n) {
    switch (type) {
      case ReportFailureType.network:
        return l10n.connectionErrorTitle;
      case ReportFailureType.notLoggedIn:
        return l10n.notLoggedInTitle;
      case ReportFailureType.invalidData:
        return l10n.invalidDataTitle;
      case ReportFailureType.notFound:
      case ReportFailureType.notAllowed:
      case ReportFailureType.invalidState:
      case ReportFailureType.invalidInput:
      case ReportFailureType.unknown:
        return l10n.genericErrorTitle;
    }
  }

  String _mapFailureMessage(ReportFailureType type, AppLocalizations l10n) {
    switch (type) {
      case ReportFailureType.network:
        return l10n.connectionErrorMessage;
      case ReportFailureType.notLoggedIn:
        return l10n.notLoggedInMessage;
      case ReportFailureType.invalidData:
        return l10n.invalidDataMessage;
      case ReportFailureType.notFound:
      case ReportFailureType.notAllowed:
      case ReportFailureType.invalidState:
      case ReportFailureType.invalidInput:
      case ReportFailureType.unknown:
        return l10n.genericErrorMessage;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return BlocConsumer<CreateReportCubit, CreateReportState>(
      listener: (context, state) {
        if (state is CreateReportSuccess) {
          context.go(AppRoutes.reportCreated, extra: state.referenceId);
        }
      },
      builder: (context, state) {
        final cubit = context.read<CreateReportCubit>();

        final form = state is CreateReportFormState
            ? state
            : CreateReportFormState(
                isLost: true,
                title: '',
                date: _initialDate,
                photos: const [],
                rejectedPhotoIndices: const {},
                errors: const {},
              );

        final isDirty = _isFormDirty(state);
        final isSubmitting = form.isSubmitting;
        final errors = form.errors;

        if (_titleController.text != form.title) {
          _titleController.value = _titleController.value.copyWith(
            text: form.title,
            selection: TextSelection.collapsed(offset: form.title.length),
          );
        }

        final hasRejectedPhotos =
            form.hasInvalidFile || form.rejectedPhotoIndices.isNotEmpty;
        final hasValidationErrors =
            errors.isNotEmpty || form.questionsError != null;

        return PopScope(
          canPop: !isDirty,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final shouldDiscard = await _showDiscardDialog(context);
            if (shouldDiscard && mounted) {
              _navigateBack();
            }
          },
          child: Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              elevation: 0,
              scrolledUnderElevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => _onClose(isDirty),
              ),
              titleSpacing: 0,
              title: Text(
                l10n.createReport,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: colors.onSurface,
                ),
              ),
            ),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    // ── Top Error Banners ──
                    if (form.initialDataFailure != null) ...[
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          16.w,
                          8.h,
                          16.w,
                          4.h,
                        ),
                        child: ErrorBanner(
                          title: _mapFailureTitle(form.initialDataFailure!, l10n),
                          message:
                              _mapFailureMessage(form.initialDataFailure!, l10n),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          16.w,
                          0,
                          16.w,
                          4.h,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton.icon(
                            onPressed: () {
                              final lang =
                                  Localizations.localeOf(context).languageCode;
                              cubit.loadInitialData(lang: lang);
                            },
                            icon: const Icon(Icons.refresh, size: 16),
                            label: Text(l10n.retry),
                          ),
                        ),
                      ),
                    ] else if (form.submitFailure != null)
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          16.w,
                          8.h,
                          16.w,
                          4.h,
                        ),
                        child: ErrorBanner(
                          title: _mapFailureTitle(form.submitFailure!, l10n),
                          message: _mapFailureMessage(form.submitFailure!, l10n),
                        ),
                      )
                    else if (hasRejectedPhotos)
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          16.w,
                          8.h,
                          16.w,
                          4.h,
                        ),
                        child: ErrorBanner(
                          title: l10n.invalidFileBannerTitle,
                          message: l10n.invalidFileBannerMessage,
                        ),
                      )
                    else if (hasValidationErrors)
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          16.w,
                          8.h,
                          16.w,
                          4.h,
                        ),
                        child: ErrorBanner(
                          title: l10n.requiredFieldsBannerTitle,
                          message: l10n.requiredFieldsBannerMessage,
                        ),
                      ),

                    // ── Scrollable form ─────────────────────────────────────────
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          16.w,
                          8.h,
                          16.w,
                          40.h,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.prefill != null) ...[
                              _PrefilledNote(text: l10n.createReportPrefilledNote),
                              SizedBox(height: 16.h),
                            ],
                            // ── Report type toggle ──────────────────────────────
                            ReportTypeToggle(
                              isLost: form.isLost,
                              onChanged: cubit.toggleReportType,
                            ),
                            SizedBox(height: 20.h),

                            // ── Item title ──────────────────────────────────────
                            AppTextField(
                              label: l10n.itemTitle,
                              hint: l10n.itemTitleHint,
                              controller: _titleController,
                              isRequired: true,
                              maxLength: AppLimits.reportTitleMaxLength,
                              showErrorIcon: true,
                              errorText: _mapTitleError(errors['title'], l10n),
                              onChanged: cubit.updateTitle,
                            ),
                            SizedBox(height: 16.h),

                            // ── Description (optional) ──────────────────────────
                            AppTextField(
                              key: const ValueKey('create_report_description'),
                              label: l10n.descriptionLabel,
                              hint: l10n.descriptionHint,
                              controller: _descriptionController,
                              minLines: 3,
                              maxLines: 4,
                              maxLength: AppLimits.reportDescriptionMaxLength,
                              onChanged: cubit.updateDescription,
                            ),
                            SizedBox(height: 16.h),

                            // ── Category ────────────────────────────────────────
                            CategorySelectorField(
                              categories: form.categories,
                              selectedId: form.categoryId,
                              isLoading: form.isLoadingData,
                              errorText: errors.containsKey('category')
                                  ? l10n.categoryRequired
                                  : null,
                              onSelected: cubit.selectCategory,
                            ),
                            SizedBox(height: 16.h),

                            // ── District / Area ─────────────────────────────────
                            DistrictSelectorField(
                              areas: form.areas,
                              selectedId: form.areaId,
                              isLoading: form.isLoadingData,
                              errorText: errors.containsKey('district')
                                  ? l10n.districtRequired
                                  : null,
                              onSelected: cubit.selectDistrict,
                            ),
                            SizedBox(height: 16.h),

                            // ── Date ────────────────────────────────────
                            DatePickerField(
                              selectedDate: form.date,
                              onDateSelected: cubit.selectDate,
                            ),
                            SizedBox(height: 20.h),

                            // ── Private Details ──────────────────────────────────
                            AppTextField(
                              controller: _privateDetailsController,
                              label: l10n.privateDetailsLabel,
                              hint: l10n.privateDetailsHint,
                              helperText: l10n.privateDetailsHelper,
                              maxLength: AppLimits.reportPrivateDetailsMaxLength,
                              minLines: 2,
                              maxLines: 4,
                              onChanged: cubit.updatePrivateDetails,
                            ),
                            SizedBox(height: 20.h),

                            // ── Verification Questions (Found reports only) ─────
                            if (!form.isLost) ...[
                              VerificationQuestionsForm(
                                questions: form.questions,
                                onChanged: cubit.updateQuestions,
                                errorText:
                                    VerificationQuestionsForm.questionsErrorText(
                                  form.questionsError,
                                  l10n,
                                ),
                              ),
                              SizedBox(height: 20.h),
                            ],

                            // ── Photos ──────────────────────────────────────────
                            PhotoUploaderWidget(
                              photos: form.photos,
                              rejectedIndices: form.rejectedPhotoIndices,
                              isRequired: !form.isLost,
                              errorText: errors.containsKey('photos')
                                  ? l10n.photosRequired
                                  : null,
                              onAddPhoto: cubit.pickPhoto,
                              onRemovePhoto: cubit.removePhoto,
                            ),
                            SizedBox(height: 16.h),
                          ],
                        ),
                      ),
                    ),

                    // ── Sticky submit button ────────────────────────────────────
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          16.w,
                          12.h,
                          16.w,
                          12.h,
                        ),
                        child: AppButton(
                          label: l10n.submitReport,
                          isLoading: isSubmitting,
                          onPressed: cubit.submit,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// "Filled in from your description, check it before submitting."
class _PrefilledNote extends StatelessWidget {
  const _PrefilledNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      key: const ValueKey('create_report_prefilled_note'),
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome_rounded, size: 18.r, color: colors.primary),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13.sp, color: colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
