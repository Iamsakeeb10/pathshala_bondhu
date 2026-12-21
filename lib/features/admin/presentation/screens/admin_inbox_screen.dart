import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../data/services/admin_v1_service.dart';
import '../../models/admin_session.dart';
import '../../models/admin_v1_models.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import 'admin_notices_screen.dart';

class AdminInboxScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service? service;

  const AdminInboxScreen({super.key, required this.session, this.service});

  @override
  State<AdminInboxScreen> createState() => _AdminInboxScreenState();
}

class _AdminInboxScreenState extends State<AdminInboxScreen> {
  late final AdminV1Service _service;
  bool _loading = true;
  bool _forbidden = false;
  String? _error;
  List<AdminReceivedNotification> _items = const [];
  int _unreadCount = 0;
  int _page = 1;
  bool _hasMore = false;
  bool _loadingMore = false;
  String? _moreError;
  String? _markingId;
  String? _deletingId;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    _load();
  }

  Future<void> _load({bool more = false}) async {
    if (!mounted) return;
    final nextPage = more ? _page + 1 : 1;
    setState(() {
      if (more) {
        _loadingMore = true;
        _moreError = null;
      } else {
        _loading = true;
        _error = null;
        _forbidden = false;
      }
    });
    try {
      final page = await _service.getReceivedNotifications(page: nextPage);
      var unreadCount = _unreadCount;
      if (!more) {
        try {
          unreadCount = await _service.getUnreadNotificationCount();
        } catch (_) {
          unreadCount = page.items.where((item) => !item.isRead).length;
        }
      }
      if (!mounted) return;
      setState(() {
        _items = more ? [..._items, ...page.items] : page.items;
        _unreadCount = unreadCount;
        _page = page.page;
        _hasMore = page.hasMore;
        _loading = false;
        _loadingMore = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        if (more) {
          _moreError = adminErrorText(error);
        } else {
          _forbidden = isAdminApiForbidden(error);
          _error = adminErrorText(error);
          _unreadCount = 0;
        }
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  Future<void> _markRead(AdminReceivedNotification item) async {
    if (item.isRead || item.id.isEmpty || _markingId != null) return;
    setState(() => _markingId = item.id);
    try {
      await _service.markNotificationRead(item.id);
      if (!mounted) return;
      setState(() {
        _items = [
          for (final current in _items)
            current.id == item.id ? current.copyWith(isRead: true) : current,
        ];
        if (_unreadCount > 0) _unreadCount -= 1;
        _markingId = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _markingId = null);
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  Future<void> _delete(AdminReceivedNotification item) async {
    if (item.id.isEmpty || _deletingId != null) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.translate('admin_delete_notification')),
        content: Text(l10n.translate('admin_delete_notification_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.translate('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.translate('delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deletingId = item.id);
    try {
      await _service.deleteNotification(item.id);
      if (!mounted) return;
      setState(() {
        _items = _items
            .where((current) => current.id != item.id)
            .toList(growable: false);
        if (!item.isRead && _unreadCount > 0) _unreadCount -= 1;
        _deletingId = null;
      });
      showAdminSnack(context, l10n.translate('admin_notification_deleted'));
    } catch (error) {
      if (!mounted) return;
      setState(() => _deletingId = null);
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  bool get _canViewSentHistory {
    final policy = AdminAccessPolicy(widget.session);
    if (policy.isRouteDenied('/admin/notifications/history')) return false;
    return canSendNotifications(policy, AdminAction.view);
  }

  Future<void> _openSentHistory() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            AdminNoticesScreen(session: widget.session, historyOnly: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_forbidden && _canViewSentHistory) {
      return AdminNoticesScreen(session: widget.session, historyOnly: true);
    }
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('admin_inbox'),
            subtitle: _unreadCount > 0
                ? l10n
                      .translate('admin_unread_count')
                      .replaceAll('{count}', '$_unreadCount')
                : null,
          ),
          Expanded(
            child: _forbidden
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.w),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.mark_email_unread_outlined,
                            size: 44.sp,
                            color: AppColors.mutedOf(context),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            l10n.translate('admin_inbox_unavailable'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: AppColors.mutedOf(context),
                            ),
                          ),
                          if (_canViewSentHistory) ...[
                            SizedBox(height: 16.h),
                            FilledButton(
                              onPressed: _openSentHistory,
                              child: Text(l10n.translate('admin_sent_notices')),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                : AdminAsyncBody(
                    loading: _loading,
                    hasData: _items.isNotEmpty,
                    forbidden: false,
                    error: _error,
                    empty: _items.isEmpty,
                    emptyMessage: l10n.translate('admin_no_notifications'),
                    emptyIcon: Icons.notifications_none_rounded,
                    onRetry: _load,
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification.metrics.extentAfter < 200 &&
                            _hasMore &&
                            !_loadingMore &&
                            _moreError == null) {
                          _load(more: true);
                        }
                        return false;
                      },
                      child: AppRefreshable(
                        onRefresh: _load,
                        child: ListView(
                          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
                          children: [
                            if (_error != null)
                              Padding(
                                padding: EdgeInsets.only(bottom: 8.h),
                                child: AdminInlineBanner(
                                  message: localizeAdminError(context, _error),
                                  onRetry: _load,
                                ),
                              ),
                            AppGroupedCard(
                              children: [
                                for (final item in _items)
                                  Builder(
                                    builder: (context) {
                                      final marking = _markingId == item.id;
                                      final deleting = _deletingId == item.id;
                                      final busy = marking || deleting;
                                      return AppListRow(
                                        icon: item.isRead
                                            ? Icons.drafts_outlined
                                            : Icons.mark_email_unread_outlined,
                                        title: item.title.isEmpty
                                            ? l10n.translate(
                                                'admin_notification',
                                              )
                                            : item.title,
                                        subtitle: [
                                          if (item.message.trim().isNotEmpty)
                                            item.message.trim(),
                                          if ((item.date ?? '')
                                              .trim()
                                              .isNotEmpty)
                                            adminDateDisplay(item.date),
                                        ].join(' · '),
                                        onTap:
                                            !item.isRead &&
                                                !busy &&
                                                item.id.isNotEmpty
                                            ? () => _markRead(item)
                                            : null,
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (!item.isRead)
                                              IconButton(
                                                tooltip: l10n.translate(
                                                  'admin_mark_read',
                                                ),
                                                onPressed:
                                                    busy || item.id.isEmpty
                                                    ? null
                                                    : () => _markRead(item),
                                                icon: marking
                                                    ? SizedBox(
                                                        width: 18.sp,
                                                        height: 18.sp,
                                                        child:
                                                            const CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                            ),
                                                      )
                                                    : const Icon(
                                                        Icons.done_rounded,
                                                      ),
                                              ),
                                            IconButton(
                                              tooltip: l10n.translate('delete'),
                                              onPressed: busy || item.id.isEmpty
                                                  ? null
                                                  : () => _delete(item),
                                              icon: deleting
                                                  ? SizedBox(
                                                      width: 18.sp,
                                                      height: 18.sp,
                                                      child:
                                                          const CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                          ),
                                                    )
                                                  : const Icon(
                                                      Icons
                                                          .delete_outline_rounded,
                                                    ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                            AdminLoadMoreFooter(
                              loading: _loadingMore,
                              error: _moreError,
                              hasMore: _hasMore,
                              onLoadMore: () => _load(more: true),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
