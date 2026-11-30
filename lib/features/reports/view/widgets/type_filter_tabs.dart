import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:found_it/core/localization/app_localizations.dart';
import 'package:found_it/features/reports/view/cubit/my_reports_state.dart';

/// Lost/Found chips shown under the status tabs on My Reports.
class TypeFilterTabs extends StatelessWidget {
  const TypeFilterTabs({
    super.key,
    required this.selectedType,
    required this.onTypeSelected,
  });

  final MyReportsTypeFilter selectedType;
  final ValueChanged<MyReportsTypeFilter> onTypeSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    final tabs = [
      (MyReportsTypeFilter.all, l10n.tabAll),
      (MyReportsTypeFilter.lost, l10n.typeLost),
      (MyReportsTypeFilter.found, l10n.typeFound),
    ];

    return SizedBox(
      height: 38.h,
      child: ListView.separated(
        padding: EdgeInsetsDirectional.symmetric(horizontal: 16.w),
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final (filter, label) = tabs[index];
          final isSelected = filter == selectedType;

          return InkWell(
            key: ValueKey('my_reports_type_${filter.name}'),
            onTap: () => onTypeSelected(filter),
            borderRadius: BorderRadius.circular(20.r),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: 14.w,
                vertical: 6.h,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? colors.primary.withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: isSelected ? colors.primary : colors.outline,
                  width: 1,
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? colors.primary : colors.onSurface,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
