import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../data/services/admin_fees_service.dart';
import '../../models/admin_fees.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_json.dart';
import '../../models/admin_session.dart';
import '../../providers/admin_fees_providers.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_fee_widgets.dart';
import '../widgets/admin_form_widgets.dart';

class AdminFeeReminderScreen extends StatefulWidget {
  final AdminSession session;
  final String? initialClassId;
  final String? initialMonth;
  final int? initialYear;
  final AdminFeesService? service;
  final List<AdminMonthlyFee> unpaidFees;

  const AdminFeeReminderScreen({
    super.key,
    required this.session,
    this.initialClassId,
    this.initialMonth,
    this.initialYear,
    this.service,
    this.unpaidFees = const [],
  });

  @override
  State<AdminFeeReminderScreen> createState() => _AdminFeeReminderScreenState();
}

class _AdminFeeReminderScreenState extends State<AdminFeeReminderScreen> {
  late final AdminFeesService _service;
  late final AdminFeeReminderProvider _provider;
  late final TextEditingController _titleController;
  late final TextEditingController _messageController;
  String _audience = 'students';
  String _channel = 'push';
  String? _classId;
  List<AdminOption> _classes = const [];
  bool _seeded = false;
  Map<String, List<String>> _fieldErrors = const {};

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _canSend =>
      canSendNotifications(_policy, AdminAction.create) &&
      canManageFees(_policy, AdminAction.view);

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminFeesService();
    _provider = AdminFeeReminderProvider(service: _service);
    _titleController = TextEditingController();
    _messageController = TextEditingController();
    _classId = widget.initialClassId;
    if (_classId != null && _classId!.isNotEmpty) _audience = 'class';
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  @override
  void dispose() {
    _provider.dispose();
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (!_seeded) {
      _seeded = true;
      setState(() {
        _titleController.text = l10n.translate('admin_send_reminder_title');
        final month = adminMonthLabel(
          l10n,
          widget.initialMonth ?? adminMonthFromDate(DateTime.now()),
        );
        final year = widget.initialYear ?? DateTime.now().year;
        _messageController.text = l10n
            .translate('admin_payment_request_message')
            .replaceAll('{month}', month)
            .replaceAll('{year}', '$year');
        final recipients = _individualRecipients;
        if (recipients.isNotEmpty) {
          _audience = 'individual';
          _selectedUserIds.addAll(recipients.keys);
        } else if (widget.unpaidFees.isNotEmpty) {
          final classIds = widget.unpaidFees
              .map((fee) => fee.classId?.trim() ?? '')
              .where((id) => id.isNotEmpty)
              .toSet();
          if (classIds.length == 1) {
            _classId ??= classIds.first;
          }
          _audience = 'class';
        } else if (widget.initialClassId != null &&
            widget.initialClassId!.isNotEmpty) {
          _audience = 'class';
        }
      });
    }
    if (!_canSend) return;
    try {
      final classes = await _service.getNotificationClasses();
      if (mounted && classes.isNotEmpty) {
        setState(() => _classes = classes);
      }
    } catch (_) {
      try {
        final page = await _service.getUnpaidFees();
        final seen = <String>{};
        final classes = <AdminOption>[];
        for (final fee in page.items) {
          final id = fee.classId ?? '';
          if (id.isEmpty || !seen.add(id)) continue;
          classes.add(AdminOption(id: id, label: fee.className ?? id));
        }
        if (mounted) setState(() => _classes = classes);
      } catch (_) {}
    }
  }

  final Set<String> _selectedUserIds = {};

  Map<String, String> get _individualRecipients {
    final recipients = <String, String>{};
    var missing = false;
    for (final fee in widget.unpaidFees) {
      final student = fee.raw['student'] is Map
          ? AdminJson.map(fee.raw['student'])
          : const <String, dynamic>{};
      final parent = student['parent'] is Map
          ? AdminJson.map(student['parent'])
          : fee.raw['parent'] is Map
          ? AdminJson.map(fee.raw['parent'])
          : const <String, dynamic>{};
      final userId =
          AdminJson.firstString(parent, const ['user_id']) ??
          AdminJson.firstString(student, const ['parent_user_id']) ??
          AdminJson.firstString(fee.raw, const ['parent_user_id']);
      if (userId == null || userId.isEmpty) {
        missing = true;
        continue;
      }
      recipients[userId] = fee.studentName ?? userId;
    }
    return missing ? const {} : recipients;
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context)!;
    if (_provider.isSending) return;
    if (_titleController.text.trim().isEmpty) {
      showAdminSnack(context, l10n.translate('admin_reminder_title_required'));
      return;
    }
    if (_messageController.text.trim().isEmpty) {
      showAdminSnack(context, l10n.translate('admin_message_required'));
      return;
    }
    if (_audience == 'individual' && _selectedUserIds.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_select_recipient'));
      return;
    }
    if (_audience == 'class' && (_classId == null || _classId!.isEmpty)) {
      showAdminSnack(context, l10n.translate('admin_select_class_first'));
      return;
    }
    final result = await _provider.send(
      title: _titleController.text.trim(),
      message: _messageController.text.trim(),
      audience: _audience,
      deliveryChannel: _channel,
      classId: _audience == 'class' ? _classId : null,
      userIds: _audience == 'individual' ? _selectedUserIds.toList() : null,
    );
    if (!mounted) return;
    if (result != null) {
      showAdminSnack(
        context,
        result.message ?? l10n.translate('admin_fee_reminder_sent'),
      );
      Navigator.of(context).pop(true);
    } else {
      setState(() => _fieldErrors = _provider.fieldErrors);
      if (_fieldErrors.isEmpty && _provider.errorMessage != null) {
        showAdminSnack(
          context,
          localizeAdminError(context, _provider.errorMessage),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ChangeNotifierProvider<AdminFeeReminderProvider>.value(
      value: _provider,
      child: Consumer<AdminFeeReminderProvider>(
        builder: (context, provider, _) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Column(
              children: [
                CustomAppBar(
                  title: l10n.translate('admin_send_reminder_title'),
                ),
                Expanded(
                  child: !_canSend
                      ? EmptyState(
                          icon: Icons.lock_outline,
                          message: l10n.translate('admin_permission_denied'),
                        )
                      : ListView(
                          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                          children: [
                            AdminFormCard(
                              children: [
                                CustomTextField(
                                  label: l10n.translate('admin_reminder_title'),
                                  controller: _titleController,
                                  maxLength: 255,
                                  validator: (_) => _serverError('title'),
                                ),
                                SizedBox(height: 16.h),
                                CustomTextField(
                                  label: l10n.translate(
                                    'admin_reminder_message',
                                  ),
                                  controller: _messageController,
                                  maxLines: 4,
                                  validator: (_) => _serverError('message'),
                                ),
                                SizedBox(height: 16.h),
                                AdminLabeledField(
                                  label: l10n.translate('admin_audience'),
                                  child: Wrap(
                                    spacing: 8.w,
                                    children: [
                                      AppFilterChip(
                                        label: l10n.translate(
                                          'admin_all_parents',
                                        ),
                                        selected: _audience == 'students',
                                        onTap: () => setState(
                                          () => _audience = 'students',
                                        ),
                                      ),
                                      AppFilterChip(
                                        label: l10n.translate(
                                          'admin_one_class',
                                        ),
                                        selected: _audience == 'class',
                                        onTap: () =>
                                            setState(() => _audience = 'class'),
                                      ),
                                      if (_individualRecipients.isNotEmpty)
                                        AppFilterChip(
                                          label: l10n.translate(
                                            'admin_unpaid_students',
                                          ),
                                          selected: _audience == 'individual',
                                          onTap: () => setState(
                                            () => _audience = 'individual',
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                for (final field in const [
                                  'title',
                                  'message',
                                  'type',
                                  'class_id',
                                  'user_ids',
                                  'delivery_channel',
                                ])
                                  if (_serverError(field) != null)
                                    Padding(
                                      padding: EdgeInsets.only(top: 6.h),
                                      child: Text(
                                        _serverError(field)!,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: AppColors.error,
                                        ),
                                      ),
                                    ),
                                if (_audience == 'class') ...[
                                  SizedBox(height: 16.h),
                                  AdminFormDropdown<String>(
                                    label: l10n.translate('admin_class_batch'),
                                    value: _classId,
                                    hint: l10n.translate('admin_select_class'),
                                    items: _classes
                                        .map(
                                          (option) => DropdownMenuItem<String>(
                                            value: option.id,
                                            child: Text(
                                              option.label,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(growable: false),
                                    onChanged: (value) =>
                                        setState(() => _classId = value),
                                  ),
                                ],
                                if (_audience == 'individual') ...[
                                  SizedBox(height: 16.h),
                                  Wrap(
                                    spacing: 8.w,
                                    runSpacing: 8.h,
                                    children: [
                                      for (final entry
                                          in _individualRecipients.entries)
                                        AppFilterChip(
                                          label: entry.value,
                                          selected: _selectedUserIds.contains(
                                            entry.key,
                                          ),
                                          onTap: () => setState(() {
                                            if (!_selectedUserIds.remove(
                                              entry.key,
                                            )) {
                                              _selectedUserIds.add(entry.key);
                                            }
                                          }),
                                        ),
                                    ],
                                  ),
                                ],
                                SizedBox(height: 16.h),
                                AdminLabeledField(
                                  label: l10n.translate(
                                    'admin_delivery_channel',
                                  ),
                                  child: Wrap(
                                    spacing: 8.w,
                                    runSpacing: 8.h,
                                    children: [
                                      AppFilterChip(
                                        label: l10n.translate(
                                          'admin_channel_push',
                                        ),
                                        selected: _channel == 'push',
                                        onTap: () =>
                                            setState(() => _channel = 'push'),
                                      ),
                                      AppFilterChip(
                                        label: l10n.translate(
                                          'admin_channel_sms',
                                        ),
                                        selected: _channel == 'sms',
                                        onTap: () =>
                                            setState(() => _channel = 'sms'),
                                      ),
                                      AppFilterChip(
                                        label: l10n.translate(
                                          'admin_channel_both',
                                        ),
                                        selected: _channel == 'both',
                                        onTap: () =>
                                            setState(() => _channel = 'both'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20.h),
                            CustomButton(
                              text: l10n.translate('admin_send_reminder'),
                              icon: Icons.send_rounded,
                              isLoading: provider.isSending,
                              onPressed: _send,
                            ),
                          ],
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
