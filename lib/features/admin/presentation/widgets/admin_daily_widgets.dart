import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import 'admin_form_widgets.dart';

/// Shared state for a list that loads, refreshes, and pages.
mixin AdminLoadState on ChangeNotifier {
  bool isLoading = false;
  bool isLoadingMore = false;
  bool isInitialized = false;
  bool isForbidden = false;
  String? errorMessage;
  String? loadMoreError;
  int generation = 0;

  bool get hasError => errorMessage != null;

  ApiException asApiException(Object error) {
    if (error is ApiException) return error;
    return AdminApiHelperFallback.unexpected;
  }
}

class AdminApiHelperFallback {
  static const unexpected = ApiException(
    kind: ApiErrorKind.unknown,
    message: 'Something went wrong. Please try again.',
  );
}

bool adminWriteIsUncertain(ApiException error) =>
    error.isNetwork ||
    error.isTimeout ||
    error.statusCode == null && error.isServerError;

/// Result of a write request.
class AdminWriteOutcome {
  final bool success;
  final String? message;
  final bool uncertain;
  final Map<String, List<String>> fieldErrors;
  final bool forbidden;
  final bool notFound;

  const AdminWriteOutcome({
    required this.success,
    this.message,
    this.uncertain = false,
    this.fieldErrors = const {},
    this.forbidden = false,
    this.notFound = false,
  });

  factory AdminWriteOutcome.failure(ApiException error) {
    return AdminWriteOutcome(
      success: false,
      message: error.message,
      uncertain: error.isNetwork || error.isTimeout,
      fieldErrors: error.fieldErrors,
      forbidden: error.isForbidden,
      notFound: error.isNotFound || error.kind == ApiErrorKind.notFound,
    );
  }
}

extension on ApiException {
  bool get isNotFound => kind == ApiErrorKind.notFound;
}

String adminStatusLabel(AppLocalizations l10n, String status) {
  switch (status.trim().toLowerCase()) {
    case 'present':
    case 'marked':
      return l10n.translate('present');
    case 'already':
    case 'already_marked':
      return l10n.translate('scan_already_marked');
    case 'invalid':
      return l10n.translate('scan_invalid_card');
    case 'refused':
      return l10n.translate('admin_scan_refused');
    case 'absent':
      return l10n.translate('absent');
    case 'late':
      return l10n.translate('late');
    case 'leave':
      return l10n.translate('leave');
    case 'excused':
      return l10n.translate('admin_excused');
    case 'pending':
      return l10n.translate('admin_status_pending');
    case 'approved':
      return l10n.translate('admin_status_approved');
    case 'rejected':
      return l10n.translate('admin_status_rejected');
    case 'cancelled':
    case 'canceled':
      return l10n.translate('admin_status_cancelled');
    case '':
    case 'none':
      return l10n.translate('admin_not_marked');
    default:
      return status;
  }
}

Color adminStatusColor(BuildContext context, String status) {
  switch (status.trim().toLowerCase()) {
    case 'present':
    case 'marked':
    case 'approved':
      return AppColors.primary;
    case 'absent':
    case 'rejected':
    case 'invalid':
    case 'refused':
      return AppColors.error;
    default:
      return AppColors.mutedOf(context);
  }
}

class AdminStatusLabel extends StatelessWidget {
  final String status;

  const AdminStatusLabel({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = adminStatusColor(context, status);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        adminStatusLabel(l10n, status),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class AdminInlineBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final IconData icon;

  const AdminInlineBanner({
    super.key,
    required this.message,
    this.onRetry,
    this.icon = Icons.cloud_off_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warningContainerOf(context),
        borderRadius: BorderRadius.circular(12.r),
      ),
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 8.w, 8.h),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18.sp,
            color: AppColors.onWarningContainerOf(context),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.onWarningContainerOf(context),
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: Text(
                l10n.translate('retry'),
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onWarningContainerOf(context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AdminForbiddenState extends StatelessWidget {
  final String? message;

  const AdminForbiddenState({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final detail = (message ?? '').trim();
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 48.sp,
              color: AppColors.mutedOf(context),
            ),
            SizedBox(height: 16.h),
            Text(
              l10n.translate('admin_access_denied'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.inkOf(context),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              detail.isEmpty
                  ? l10n.translate('admin_permission_denied')
                  : localizeAdminError(context, detail),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chooses loading, forbidden, error, empty, or content for a loaded section.
class AdminAsyncBody extends StatelessWidget {
  final bool loading;
  final bool hasData;
  final bool forbidden;
  final String? error;
  final bool empty;
  final String emptyMessage;
  final IconData emptyIcon;
  final VoidCallback onRetry;
  final Widget child;
  final VoidCallback? onClearFilters;
  final bool filteredEmpty;
  final Widget? loadingWidget;

  const AdminAsyncBody({
    super.key,
    required this.loading,
    required this.hasData,
    required this.forbidden,
    required this.error,
    required this.empty,
    required this.emptyMessage,
    required this.onRetry,
    required this.child,
    this.emptyIcon = Icons.inbox_outlined,
    this.onClearFilters,
    this.filteredEmpty = false,
    this.loadingWidget,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (loading && !hasData) {
      return loadingWidget ??
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            child: LoadingShimmer.list(),
          );
    }
    if (forbidden && !hasData) {
      return AdminForbiddenState(message: error);
    }
    if (error != null && !hasData) {
      return ErrorState(
        message: localizeAdminError(context, error),
        onRetry: onRetry,
        icon: Icons.wifi_off_rounded,
      );
    }
    if (empty) {
      return EmptyState(
        icon: filteredEmpty ? Icons.filter_alt_off_outlined : emptyIcon,
        message: filteredEmpty
            ? l10n.translate('admin_no_filter_results')
            : emptyMessage,
        onAction: filteredEmpty ? onClearFilters : null,
        actionLabel: filteredEmpty
            ? l10n.translate('admin_clear_filters')
            : null,
      );
    }
    return child;
  }
}

class AdminLoadMoreFooter extends StatelessWidget {
  final bool loading;
  final String? error;
  final bool hasMore;
  final VoidCallback onLoadMore;

  const AdminLoadMoreFooter({
    super.key,
    required this.loading,
    required this.error,
    required this.hasMore,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (loading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Center(
          child: SizedBox(
            width: 22.w,
            height: 22.w,
            child: const CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }
    if (error != null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: AdminInlineBanner(
          message: localizeAdminError(context, error),
          onRetry: onLoadMore,
        ),
      );
    }
    if (!hasMore) return SizedBox(height: 8.h);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: OutlinedButton(
        onPressed: onLoadMore,
        child: Text(l10n.translate('admin_load_more')),
      ),
    );
  }
}

class AdminFieldError extends StatelessWidget {
  final String? message;

  const AdminFieldError(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    if (message == null || message!.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.only(top: 6.h),
      child: Text(
        message!,
        style: TextStyle(fontSize: 12.sp, color: AppColors.error),
      ),
    );
  }
}

BoxDecoration adminCard(BuildContext context) =>
    dashboardCardDecoration(context);

String? adminFirstFieldError(
  Map<String, List<String>> errors,
  List<String> fields,
) {
  for (final field in fields) {
    final list = errors[field];
    if (list != null && list.isNotEmpty) return list.first;
  }
  for (final entry in errors.entries) {
    if (fields.any((field) => entry.key.startsWith('$field.'))) {
      if (entry.value.isNotEmpty) return entry.value.first;
    }
  }
  return null;
}
