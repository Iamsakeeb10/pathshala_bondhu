import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../data/services/admin_notification_service.dart';
import '../../models/admin_daily_work.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_session.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';

class AdminNoticesScreen extends StatefulWidget {
  final AdminSession session;
  final bool historyOnly;
  final AdminAbsenceNotice? absenceNotice;
  final AdminNotificationService? service;

  const AdminNoticesScreen({
    super.key,
    required this.session,
    this.historyOnly = false,
    this.absenceNotice,
    this.service,
  });

  @override
  State<AdminNoticesScreen> createState() => _AdminNoticesScreenState();
}

class _AdminNoticesScreenState extends State<AdminNoticesScreen> {
  late final AdminNotificationService _service;
  late String _section;

  final _title = TextEditingController();
  final _message = TextEditingController();
  String _audience = 'students';
  String _channel = 'push';
  String? _classId;
  String? _recipientClassId;
  String _recipientKind = 'student';
  final Set<String> _selectedUserIds = {};
  final Map<String, String> _presetRecipients = {};

  List<AdminOption> _classes = const [];
  String? _classesError;
  bool _optionsLoading = false;

  List<AdminNoticeRecipient> _recipients = const [];
  bool _recipientsLoading = false;
  String? _recipientsError;

  bool _sending = false;
  String? _sendError;
  bool _sendUncertain = false;
  Map<String, List<String>> _fieldErrors = const {};
  final Map<String, String> _localErrors = {};
  bool _seeded = false;

  List<AdminSentNotice> _history = const [];
  bool _historyLoading = false;
  bool _historyLoadingMore = false;
  bool _historyInitialized = false;
  bool _historyForbidden = false;
  String? _historyError;
  String? _historyMoreError;
  bool _historyHasMore = false;
  int _historyPage = 1;
  int _historyGeneration = 0;

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _canView => canViewNotifications(_policy);
  bool get _canSend =>
      _canView && canSendNotifications(_policy, AdminAction.create);

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminNotificationService();
    _section = widget.historyOnly || !_canSend ? 'history' : 'send';
    final absence = widget.absenceNotice;
    if (absence != null) {
      _audience = absence.audience;
      _classId = absence.classId;
      if (absence.canTargetIndividuals) {
        for (final student in absence.absentStudents) {
          final id = student.notificationUserId!.trim();
          _presetRecipients[id] = student.name;
          _selectedUserIds.add(id);
        }
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_canView) return;
      if (_section == 'send') {
        _loadOptions();
      } else {
        _loadHistory();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    final absence = widget.absenceNotice;
    if (absence == null) {
      _seeded = true;
      return;
    }
    _seeded = true;
    final l10n = AppLocalizations.of(context)!;
    final names = absence.absentStudents
        .map((student) => student.name.trim())
        .where((name) => name.isNotEmpty)
        .join(', ');
    _title.text = l10n.translate('admin_absence_notice_title');
    _message.text = l10n
        .translate(
          absence.canTargetIndividuals
              ? 'admin_absence_notice_message'
              : 'admin_absence_notice_class_message',
        )
        .replaceAll('{date}', adminDateDisplay(absence.date))
        .replaceAll('{names}', names)
        .replaceAll('{class}', absence.className ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    setState(() {
      _optionsLoading = true;
      _classesError = null;
    });
    try {
      final classes = await _service.getClasses();
      if (!mounted) return;
      setState(() {
        _classes = classes;
        _optionsLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _optionsLoading = false;
        _classesError = error.message;
        if (error.isForbidden) _classesError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _optionsLoading = false;
        _classesError = AdminApiHelperFallback.unexpected.message;
      });
    }
  }

  Future<void> _loadRecipients() async {
    setState(() {
      _recipientsLoading = true;
      _recipientsError = null;
    });
    try {
      final recipients = _recipientKind == 'teacher'
          ? await _service.getTeachers()
          : await _service.getStudents(classId: _recipientClassId);
      if (!mounted) return;
      setState(() {
        _recipients = recipients;
        _recipientsLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _recipientsLoading = false;
        _recipientsError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _recipientsLoading = false;
        _recipientsError = AdminApiHelperFallback.unexpected.message;
      });
    }
  }

  Future<void> _loadHistory({bool more = false}) async {
    if (more && (_historyLoading || _historyLoadingMore || !_historyHasMore)) {
      return;
    }
    final generation = more ? _historyGeneration : ++_historyGeneration;
    final target = more ? _historyPage + 1 : 1;
    setState(() {
      if (more) {
        _historyLoadingMore = true;
        _historyMoreError = null;
      } else {
        _historyLoading = true;
      }
    });
    try {
      final page = await _service.getHistory(page: target);
      if (!mounted || generation != _historyGeneration) return;
      setState(() {
        if (more) {
          final incomingHasSent = page.items.any((item) => item.isSentRecord);
          final existing = incomingHasSent
              ? _history
                    .where((item) => item.isSentRecord)
                    .toList(growable: false)
              : _history;
          final seen = <String>{};
          _history = [
            for (final item in [...existing, ...page.items])
              if (seen.add(item.historyKey)) item,
          ];
        } else {
          _history = page.items;
        }
        _historyPage = page.info.page;
        _historyHasMore = page.info.hasMore;
        _historyLoading = false;
        _historyLoadingMore = false;
        _historyInitialized = true;
        _historyForbidden = false;
        _historyError = null;
      });
    } catch (error) {
      if (!mounted || generation != _historyGeneration) return;
      final apiError = error is ApiException
          ? error
          : AdminApiHelperFallback.unexpected;
      setState(() {
        _historyLoading = false;
        _historyLoadingMore = false;
        _historyInitialized = true;
        if (more) {
          _historyMoreError = apiError.message;
        } else {
          _historyError = apiError.message;
          _historyForbidden = apiError.isForbidden;
          if (apiError.isForbidden) _history = const [];
        }
      });
    }
  }

  bool _validate(AppLocalizations l10n) {
    _localErrors.clear();
    final title = _title.text.trim();
    if (title.isEmpty) {
      _localErrors['title'] = l10n.translate('admin_notice_title_required');
    } else if (title.length > 255) {
      _localErrors['title'] = l10n.translate('admin_notice_title_too_long');
    }
    if (_message.text.trim().isEmpty) {
      _localErrors['message'] = l10n.translate('admin_message_required');
    }
    if (_audience == 'class' && (_classId ?? '').isEmpty) {
      _localErrors['class_id'] = l10n.translate('admin_select_class_first');
    }
    if (_audience == 'individual' && _selectedUserIds.isEmpty) {
      _localErrors['user_ids'] = l10n.translate('admin_select_recipient');
    }
    setState(() {});
    return _localErrors.isEmpty;
  }

  Future<void> _send() async {
    if (_sending) return;
    final l10n = AppLocalizations.of(context)!;
    if (!_validate(l10n)) return;

    final needsConfirm =
        _channel == 'sms' || _channel == 'both' || _audience == 'all';
    if (needsConfirm) {
      final message = _audience == 'all'
          ? l10n.translate('admin_confirm_send_everyone')
          : l10n.translate('admin_confirm_send_sms');
      final confirmed = await AnimatedDialog.show<bool>(
        context: context,
        title: l10n.translate('admin_confirm_send_title'),
        message: _audience == 'all' && (_channel == 'sms' || _channel == 'both')
            ? '$message\n\n${l10n.translate('admin_confirm_send_sms')}'
            : message,
        confirmText: l10n.translate('admin_send_notice'),
        cancelText: l10n.translate('cancel'),
        icon: Icons.send_outlined,
      );
      if (confirmed != true || !mounted) return;
    }

    setState(() {
      _sending = true;
      _sendError = null;
      _sendUncertain = false;
      _fieldErrors = const {};
    });
    try {
      final result = await _service.send(
        title: _title.text.trim(),
        message: _message.text.trim(),
        audience: _audience,
        deliveryChannel: _channel,
        classId: _audience == 'class' ? _classId : null,
        userIds: _audience == 'individual' ? _selectedUserIds.toList() : null,
      );
      if (!mounted) return;
      setState(() => _sending = false);
      showAdminSnack(
        context,
        result.message ?? l10n.translate('admin_notice_sent'),
      );
      if (widget.absenceNotice != null) {
        Navigator.of(context).pop(true);
        return;
      }
      _title.clear();
      _message.clear();
      _selectedUserIds.clear();
      setState(() {
        _section = 'history';
        _history = const [];
      });
      await _loadHistory();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _fieldErrors = error.fieldErrors;
        _sendUncertain = error.isNetwork || error.isTimeout;
        _sendError = _sendUncertain
            ? l10n.translate('admin_notice_unconfirmed')
            : error.fieldErrors.isEmpty || error.isForbidden
            ? error.message
            : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _sendError = AdminApiHelperFallback.unexpected.message;
      });
    }
  }

  String? _error(String field) =>
      _localErrors[field] ?? adminFirstFieldError(_fieldErrors, [field]);

  String _audienceLabel(AppLocalizations l10n, String? audience) {
    switch ((audience ?? '').toLowerCase()) {
      case 'all':
        return l10n.translate('admin_everyone');
      case 'teachers':
        return l10n.translate('admin_teachers');
      case 'students':
        return l10n.translate('admin_all_parents');
      case 'class':
        return l10n.translate('admin_one_class');
      case 'individual':
        return l10n.translate('admin_selected_people');
      default:
        return audience ?? '';
    }
  }

  String _sentTime(String? raw) {
    final value = raw?.trim() ?? '';
    final parsed = DateTime.tryParse(value);
    if (parsed == null || !RegExp(r'\d{1,2}:\d{2}').hasMatch(value)) {
      return adminDateDisplay(value);
    }
    final local = parsed.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${adminDateDisplay(adminIsoDate(local))}, $hour:$minute';
  }

  String _channelLabel(AppLocalizations l10n, String? channel) {
    switch ((channel ?? '').toLowerCase()) {
      case 'push':
        return l10n.translate('admin_channel_push');
      case 'sms':
        return l10n.translate('admin_channel_sms');
      case 'both':
        return l10n.translate('admin_channel_both');
      default:
        return channel ?? '';
    }
  }

  void _selectSection(String section) {
    if (_section == section) return;
    setState(() => _section = section);
    if (section == 'send') {
      if (_classes.isEmpty && !_optionsLoading) _loadOptions();
    } else if (!_historyInitialized) {
      _loadHistory();
    }
  }

  Future<void> _openFilters(AppLocalizations l10n) async {
    final selected = await showAdminFilterSheet<String>(
      context: context,
      builder: (_) => _AdminNoticesFilterSheet(
        initialSection: _section,
        labels: {
          'send': l10n.translate('admin_send_notice'),
          'history': l10n.translate('admin_sent_history'),
        },
      ),
    );
    if (selected == null || !mounted) return;
    _selectSection(selected);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: _section == 'history'
                ? l10n.translate('admin_sent_history')
                : l10n.translate('admin_send_notice'),
            actions: [
              if (_canSend)
                AdminFilterButton(
                  key: const ValueKey('admin_notices_filter_button'),
                  tooltip: l10n.translate('admin_filters'),
                  active: _section == 'history',
                  onTap: () => _openFilters(l10n),
                ),
            ],
          ),
          Expanded(
            child: !_canView
                ? const AdminForbiddenState()
                : _section == 'history'
                ? _historyBody(l10n)
                : _sendBody(l10n),
          ),
        ],
      ),
    );
  }

  Widget _sendBody(AppLocalizations l10n) {
    if (!_canSend) return const AdminForbiddenState();
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      children: [
        AdminFormCard(
          children: [
            CustomTextField(
              label: l10n.translate('admin_notice_title'),
              controller: _title,
              maxLength: 255,
              enabled: !_sending,
            ),
            AdminFieldError(_error('title')),
            SizedBox(height: 16.h),
            CustomTextField(
              label: l10n.translate('admin_notice_message'),
              controller: _message,
              maxLines: 5,
              enabled: !_sending,
            ),
            AdminFieldError(_error('message')),
            SizedBox(height: 16.h),
            AdminLabeledField(
              label: l10n.translate('admin_audience'),
              child: Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  for (final audience in const [
                    'all',
                    'teachers',
                    'students',
                    'class',
                    'individual',
                  ])
                    AppFilterChip(
                      label: _audienceLabel(l10n, audience),
                      selected: _audience == audience,
                      onTap: _sending
                          ? () {}
                          : () {
                              setState(() => _audience = audience);
                              if (audience == 'individual' &&
                                  _recipients.isEmpty &&
                                  _presetRecipients.isEmpty) {
                                _loadRecipients();
                              }
                            },
                    ),
                ],
              ),
            ),
            AdminFieldError(_error('type')),
            if (_audience == 'class') ...[
              SizedBox(height: 16.h),
              if (_classesError != null)
                AdminInlineBanner(
                  message: localizeAdminError(context, _classesError),
                  onRetry: _loadOptions,
                )
              else if (_optionsLoading)
                const LinearProgressIndicator(color: AppColors.primary)
              else if (_classes.isEmpty &&
                  !(_classId != null && widget.absenceNotice != null))
                Text(
                  l10n.translate('admin_no_classes'),
                  style: TextStyle(color: AppColors.mutedOf(context)),
                )
              else
                AdminFormDropdown<String>(
                  label: l10n.translate('admin_class_batch'),
                  value: _classes.any((item) => item.id == _classId)
                      ? _classId
                      : null,
                  hint:
                      widget.absenceNotice?.className ??
                      l10n.translate('admin_select_class'),
                  items: [
                    for (final option in _classes)
                      DropdownMenuItem(
                        value: option.id,
                        child: Text(
                          option.label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _classId = value),
                ),
              AdminFieldError(_error('class_id')),
            ],
            if (_audience == 'individual') ...[
              SizedBox(height: 16.h),
              if (_presetRecipients.isNotEmpty)
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    for (final entry in _presetRecipients.entries)
                      AppFilterChip(
                        label: entry.value.isEmpty ? entry.key : entry.value,
                        selected: _selectedUserIds.contains(entry.key),
                        onTap: () => setState(() {
                          if (!_selectedUserIds.remove(entry.key)) {
                            _selectedUserIds.add(entry.key);
                          }
                        }),
                      ),
                  ],
                )
              else ...[
                Wrap(
                  spacing: 8.w,
                  children: [
                    AppFilterChip(
                      label: l10n.translate('admin_students'),
                      selected: _recipientKind == 'student',
                      onTap: () {
                        setState(() {
                          _recipientKind = 'student';
                          _recipients = const [];
                        });
                        _loadRecipients();
                      },
                    ),
                    AppFilterChip(
                      label: l10n.translate('admin_teachers'),
                      selected: _recipientKind == 'teacher',
                      onTap: () {
                        setState(() {
                          _recipientKind = 'teacher';
                          _recipients = const [];
                        });
                        _loadRecipients();
                      },
                    ),
                  ],
                ),
                if (_recipientKind == 'student' && _classes.isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  AdminFormDropdown<String>(
                    label: l10n.translate('admin_class_batch'),
                    value: _classes.any((item) => item.id == _recipientClassId)
                        ? _recipientClassId
                        : '',
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(l10n.translate('admin_all_class_batches')),
                      ),
                      for (final option in _classes)
                        DropdownMenuItem(
                          value: option.id,
                          child: Text(option.label),
                        ),
                    ],
                    onChanged: (value) {
                      setState(
                        () => _recipientClassId = (value ?? '').isEmpty
                            ? null
                            : value,
                      );
                      _loadRecipients();
                    },
                  ),
                ],
                SizedBox(height: 12.h),
                if (_recipientsLoading)
                  const LinearProgressIndicator(color: AppColors.primary)
                else if (_recipientsError != null)
                  AdminInlineBanner(
                    message: localizeAdminError(context, _recipientsError),
                    onRetry: _loadRecipients,
                  )
                else if (_recipients.isEmpty)
                  Text(
                    l10n.translate('admin_no_recipients'),
                    style: TextStyle(color: AppColors.mutedOf(context)),
                  )
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: 260.h),
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final recipient in _recipients)
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            activeColor: AppColors.primary,
                            value: _selectedUserIds.contains(recipient.userId),
                            title: Text(recipient.name),
                            subtitle: (recipient.subtitle ?? '').isEmpty
                                ? null
                                : Text(recipient.subtitle!),
                            onChanged: _sending
                                ? null
                                : (checked) => setState(() {
                                    if (checked == true) {
                                      _selectedUserIds.add(recipient.userId);
                                    } else {
                                      _selectedUserIds.remove(recipient.userId);
                                    }
                                  }),
                          ),
                      ],
                    ),
                  ),
                if (_selectedUserIds.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 6.h),
                    child: Text(
                      l10n
                          .translate('admin_selected_count')
                          .replaceAll('{count}', '${_selectedUserIds.length}'),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                  ),
              ],
              AdminFieldError(_error('user_ids')),
            ],
            SizedBox(height: 16.h),
            AdminLabeledField(
              label: l10n.translate('admin_delivery_channel'),
              child: Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  for (final channel in const ['push', 'sms', 'both'])
                    AppFilterChip(
                      label: _channelLabel(l10n, channel),
                      selected: _channel == channel,
                      onTap: _sending
                          ? () {}
                          : () => setState(() => _channel = channel),
                    ),
                ],
              ),
            ),
            AdminFieldError(_error('delivery_channel')),
          ],
        ),
        if (_sendError != null) ...[
          SizedBox(height: 12.h),
          AdminInlineBanner(
            message: _sendUncertain
                ? _sendError!
                : localizeAdminError(context, _sendError),
            icon: Icons.error_outline,
            onRetry: _sendUncertain
                ? () {
                    setState(() => _section = 'history');
                    _loadHistory();
                  }
                : null,
          ),
        ],
        SizedBox(height: 20.h),
        CustomButton(
          text: l10n.translate('admin_send_notice'),
          icon: Icons.send_rounded,
          isLoading: _sending,
          onPressed: _send,
        ),
      ],
    );
  }

  Widget _historyBody(AppLocalizations l10n) {
    return AdminAsyncBody(
      loading: _historyLoading || !_historyInitialized,
      hasData: _history.isNotEmpty,
      forbidden: _historyForbidden,
      error: _historyError,
      empty: _history.isEmpty,
      emptyMessage: l10n.translate('admin_no_sent_notices'),
      emptyIcon: Icons.notifications_none_rounded,
      onRetry: _loadHistory,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 200 &&
              _historyHasMore &&
              !_historyLoadingMore &&
              _historyMoreError == null) {
            _loadHistory(more: true);
          }
          return false;
        },
        child: AppRefreshable(
          onRefresh: _loadHistory,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            child: Column(
              children: [
                if (_historyError != null)
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: AdminInlineBanner(
                      message: localizeAdminError(context, _historyError),
                      onRetry: _loadHistory,
                    ),
                  ),
                if (_historyLoading && _history.isNotEmpty)
                  LinearProgressIndicator(
                    minHeight: 2.h,
                    color: AppColors.primary,
                  ),
                AppGroupedCard(
                  children: [
                    for (final notice in _history)
                      AppListRow(
                        icon: Icons.campaign_outlined,
                        title: notice.title.isEmpty
                            ? l10n.translate('admin_notice')
                            : notice.title,
                        subtitle: [
                          _audienceLabel(l10n, notice.audience),
                          if ((notice.className ?? '').isNotEmpty)
                            notice.className!,
                          _channelLabel(l10n, notice.channel),
                          if ((notice.sentAt ?? '').isNotEmpty)
                            _sentTime(notice.sentAt),
                        ].where((item) => item.isNotEmpty).join(' · '),
                        onTap: () => _showNotice(l10n, notice),
                      ),
                  ],
                ),
                AdminLoadMoreFooter(
                  loading: _historyLoadingMore,
                  error: _historyMoreError,
                  hasMore: _historyHasMore,
                  onLoadMore: () => _loadHistory(more: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showNotice(AppLocalizations l10n, AdminSentNotice notice) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Column(
            children: [
              CustomAppBar(
                title: l10n.translate('admin_notice_details'),
                subtitle: notice.title,
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                  children: [
                    AdminFormCard(
                      children: [
                        Text(
                          notice.title.isEmpty
                              ? l10n.translate('admin_notice')
                              : notice.title,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkOf(context),
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          notice.message.isEmpty
                              ? l10n.translate('not_available')
                              : notice.message,
                          style: TextStyle(
                            fontSize: 16.sp,
                            height: 1.45,
                            color: AppColors.inkOf(context),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    AppGroupedCard(
                      children: [
                        AppListRow(
                          icon: Icons.groups_outlined,
                          title: l10n.translate('admin_audience'),
                          subtitle: [
                            _audienceLabel(l10n, notice.audience),
                            if ((notice.className ?? '').isNotEmpty)
                              notice.className!,
                          ].where((item) => item.isNotEmpty).join(' · '),
                          trailing: const SizedBox.shrink(),
                        ),
                        AppListRow(
                          icon: Icons.send_outlined,
                          title: l10n.translate('admin_delivery_channel'),
                          subtitle: _channelLabel(l10n, notice.channel).isEmpty
                              ? l10n.translate('not_available')
                              : _channelLabel(l10n, notice.channel),
                          trailing: const SizedBox.shrink(),
                        ),
                        AppListRow(
                          icon: Icons.schedule_outlined,
                          title: l10n.translate('admin_sent_at'),
                          subtitle: (notice.sentAt ?? '').isEmpty
                              ? l10n.translate('not_available')
                              : _sentTime(notice.sentAt),
                          trailing: const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminNoticesFilterSheet extends StatefulWidget {
  final String initialSection;
  final Map<String, String> labels;

  const _AdminNoticesFilterSheet({
    required this.initialSection,
    required this.labels,
  });

  @override
  State<_AdminNoticesFilterSheet> createState() =>
      _AdminNoticesFilterSheetState();
}

class _AdminNoticesFilterSheetState extends State<_AdminNoticesFilterSheet> {
  late String _section;

  @override
  void initState() {
    super.initState();
    _section = widget.initialSection;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdminFilterSheetFrame(
      title: l10n.translate('admin_filters'),
      onApply: () => Navigator.of(context).pop(_section),
      children: [
        AdminFilterSectionLabel(l10n.translate('admin_filter_section')),
        SizedBox(height: 8.h),
        AdminFilterChipWrap(
          children: [
            for (final section in const ['send', 'history'])
              AdminFilterChipOption(
                key: ValueKey('admin_notices_filter_$section'),
                label: widget.labels[section] ?? section,
                selected: _section == section,
                onTap: () => setState(() => _section = section),
              ),
          ],
        ),
      ],
    );
  }
}
