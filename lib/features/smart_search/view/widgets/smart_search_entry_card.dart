import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:found_it/core/localization/app_localizations.dart';
import 'package:found_it/core/router/app_routes.dart';
import 'package:found_it/core/router/safe_navigation.dart';

/// The way into AI Smart Search (Story #7), shown under the Explore search
/// field: "✨ Describe what you lost - let AI find it".
class SmartSearchEntryCard extends StatelessWidget {
  const SmartSearchEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        key: const ValueKey('smart_search_entry'),
        borderRadius: BorderRadius.circular(14.r),
        onTap: () => context.pushOnce(AppRoutes.smartSearch),
        child: Container(
          padding: EdgeInsetsDirectional.symmetric(horizontal: 14.w, vertical: 11.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: colors.primary.withValues(alpha: 0.30)),
          ),
          child: Row(
            children: [
              Container(
                width: 34.r,
                height: 34.r,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.auto_awesome_rounded, size: 18.r, color: colors.primary),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.smartSearchEntryTitle,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      l10n.smartSearchEntrySubtitle,
                      style: TextStyle(fontSize: 12.sp, color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 14.r, color: colors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
