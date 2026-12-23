import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/utils/scan_feedback_sound.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/qr_camera_scanner_screen.dart';
import '../../data/services/admin_v1_service.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_session.dart';
import '../../models/admin_v1_models.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_v1_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';

class AdminQrScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service? service;
  final ScanFeedbackSound? sound;

  const AdminQrScreen({
    super.key,
    required this.session,
    this.service,
    this.sound,
  });

  @override
  State<AdminQrScreen> createState() => _AdminQrScreenState();
}

class _AdminQrScreenState extends State<AdminQrScreen> {
  late final AdminV1Service _service;
  final TextEditingController _qr = TextEditingController();
  bool _scanning = false;
  AdminScanResult? _scanResult;
  String? _scanError;

  bool _cardsLoading = true;
  bool _cardsForbidden = false;
  String? _cardsError;
  List<AdminOption> _classes = const [];
  String? _classId;
  List<AdminQrCard> _cards = const [];

  /// Increases for each load of the QR cards so an older response cannot
  /// replace the result of a newer load.
  int _cardsRequest = 0;

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool _can(AdminAction action) => canViewAdminQr(_policy, action);
  ScanFeedbackSound get _sound => widget.sound ?? ScanFeedbackSound.instance;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    _loadCards();
  }

  @override
  void dispose() {
    _qr.dispose();
    super.dispose();
  }

  Future<void> _loadCards() async {
    final request = ++_cardsRequest;
    if (!_can(AdminAction.view)) {
      setState(() {
        _cardsLoading = false;
        _cardsForbidden = true;
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _cardsLoading = true;
      _cardsError = null;
      _cardsForbidden = false;
    });
    var options = _classes;
    if (options.isEmpty) {
      try {
        final classes = await _service.getClassBatches();
        options = classes
            .map(
              (item) => AdminOption(
                id: item.id,
                label: item.name.isEmpty ? item.id : item.name,
              ),
            )
            .toList(growable: false);
      } catch (_) {
        options = const [];
      }
    }
    if (!mounted || request != _cardsRequest) return;
    final selected = _classId ?? (options.isNotEmpty ? options.first.id : null);
    if (selected == null) {
      setState(() {
        _classes = options;
        _classId = null;
        _cards = const [];
        _cardsLoading = false;
        _cardsError = null;
      });
      return;
    }
    try {
      final cards = await _service.getQrCards(classId: selected);
      if (!mounted || request != _cardsRequest) return;
      setState(() {
        _classes = options;
        _classId = selected;
        _cards = cards;
        _cardsLoading = false;
      });
    } catch (error) {
      if (!mounted || request != _cardsRequest) return;
      setState(() {
        _classes = options;
        _classId = selected;
        _cardsForbidden = isAdminApiForbidden(error);
        _cardsError = adminErrorText(error);
        _cardsLoading = false;
      });
    }
  }

  Future<void> _selectClass(String? classId) async {
    if (classId == null || classId == _classId) return;
    final request = ++_cardsRequest;
    setState(() {
      _classId = classId;
      _cardsLoading = true;
      _cardsError = null;
    });
    try {
      final cards = await _service.getQrCards(classId: classId);
      if (!mounted || request != _cardsRequest) return;
      setState(() {
        _cards = cards;
        _cardsLoading = false;
      });
    } catch (error) {
      if (!mounted || request != _cardsRequest) return;
      setState(() {
        _cardsForbidden = isAdminApiForbidden(error);
        _cardsError = adminErrorText(error);
        _cardsLoading = false;
      });
    }
  }

  Future<void> _scan() async {
    final code = _qr.text.trim();
    final l10n = AppLocalizations.of(context)!;
    if (code.isEmpty) {
      setState(() => _scanError = l10n.translate('admin_enter_qr_code'));
      unawaited(_sound.playError());
      return;
    }
    setState(() {
      _scanning = true;
      _scanError = null;
      _scanResult = null;
    });
    await _submitCode(code, clearInput: true);
  }

  /// Sends [code] to `POST /v1/admin/smart-attendance/scan` and plays the
  /// success sound only when the student was marked present now.
  Future<AdminScanResult?> _submitCode(
    String code, {
    bool clearInput = false,
  }) async {
    try {
      final result = await _service.scan(code);
      unawaited(_sound.playForResult(result.result));
      if (!mounted) return result;
      setState(() {
        _scanning = false;
        _scanResult = result;
        _scanError = null;
        if (clearInput) _qr.clear();
      });
      // Refresh the QR cards in the background so the camera can show
      // this result as soon as the scan request returns.
      unawaited(_loadCards());
      return result;
    } catch (error) {
      unawaited(_sound.playError());
      if (!mounted) return null;
      setState(() {
        _scanning = false;
        _scanResult = null;
        _scanError = adminErrorText(error);
      });
      return null;
    }
  }

  Future<QrCameraScanOutcome> _scanFromCamera(String code) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await _submitCode(code);
    if (!mounted) {
      return QrCameraScanOutcome(
        success: false,
        title: l10n.translate('admin_scan_result'),
        message: result == null
            ? (_scanError ?? '')
            : (result.message.trim().isEmpty
                  ? adminStatusLabel(l10n, result.result)
                  : result.message.trim()),
      );
    }
    if (result == null) {
      return QrCameraScanOutcome(
        success: false,
        title: l10n.translate('admin_scan_result'),
        message: localizeAdminError(context, _scanError),
      );
    }
    final name = (result.studentName ?? '').trim();
    final status = adminStatusLabel(l10n, result.result);
    final rawMessage = result.message.trim();
    return QrCameraScanOutcome(
      success: AudioScanFeedbackSound.isSuccess(result.result),
      title: name.isEmpty ? l10n.translate('admin_scan_result') : name,
      subtitle: (result.className ?? '').trim().isEmpty
          ? status
          : '${result.className!.trim()} · $status',
      message: rawMessage.isEmpty
          ? status
          : localizeAdminError(context, rawMessage),
    );
  }

  Future<void> _openCamera() async {
    if (_scanning) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => QrCameraScannerScreen(onScan: _scanFromCamera),
      ),
    );
  }

  Future<void> _openCard(AdminQrCard card) async {
    final l10n = AppLocalizations.of(context)!;
    await guardAdminBottomSheet(
      () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) {
          final token = (card.token ?? '').trim();
          final link = (card.qrUrl ?? '').trim();
          final rollNo = (card.rollNo ?? '').trim();
          return SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.translate('admin_qr_card'),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOf(sheetContext),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Container(
                    padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 22.h),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceOf(sheetContext),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: AppColors.borderOf(sheetContext),
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.qr_code_2_rounded,
                          size: 96.sp,
                          color: AppColors.inkOf(sheetContext),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          card.name.isEmpty
                              ? l10n.translate('not_available')
                              : card.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkOf(sheetContext),
                          ),
                        ),
                        if ((card.className ?? '').trim().isNotEmpty ||
                            rollNo.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Text(
                            [
                              if ((card.className ?? '').trim().isNotEmpty)
                                card.className!.trim(),
                              if (rollNo.isNotEmpty)
                                '${l10n.translate('roll')}: $rollNo',
                            ].join(' · '),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.mutedOf(sheetContext),
                            ),
                          ),
                        ],
                        if (token.isNotEmpty) ...[
                          SizedBox(height: 16.h),
                          Text(
                            l10n.translate('admin_qr_token'),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.mutedOf(sheetContext),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          SelectableText(
                            token,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                              color: AppColors.inkOf(sheetContext),
                            ),
                          ),
                        ],
                        if (link.isNotEmpty) ...[
                          SizedBox(height: 12.h),
                          Text(
                            l10n.translate('admin_qr_link'),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.mutedOf(sheetContext),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          SelectableText(
                            link,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.mutedOf(sheetContext),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    l10n.translate('admin_qr_card_hint'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.mutedOf(sheetContext),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _resetQr(AdminQrCard card) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await AnimatedDialog.show<bool>(
      context: context,
      title: l10n.translate('admin_reset_qr'),
      message:
          '${l10n.translate('admin_reset_qr_confirm')} ${card.name.isEmpty ? '' : card.name}',
      icon: Icons.qr_code_2_outlined,
      isDestructive: true,
      confirmText: l10n.translate('confirm'),
      cancelText: l10n.translate('cancel'),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _service.resetQr(card.id);
      if (!mounted) return;
      showAdminSnack(context, l10n.translate('admin_qr_reset'));
      await _loadCards();
    } catch (error) {
      if (!mounted) return;
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canScan = _can(AdminAction.create) || _can(AdminAction.edit);
    final canReset = _can(AdminAction.edit);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(title: l10n.translate('admin_qr_attendance')),
          Expanded(
            child: AdminAsyncBody(
              loading: _cardsLoading && _cards.isEmpty,
              hasData: _cards.isNotEmpty,
              forbidden: _cardsForbidden && _cards.isEmpty,
              error: _cardsError,
              empty: false,
              emptyMessage: l10n.translate('admin_no_qr_cards'),
              onRetry: _loadCards,
              child: AppRefreshable(
                onRefresh: _loadCards,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
                  children: [
                    AdminFormCard(
                      children: [
                        Text(
                          l10n.translate('admin_scan_qr'),
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkOf(context),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        TextField(
                          controller: _qr,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _scan(),
                          decoration: InputDecoration(
                            labelText: l10n.translate('admin_qr_code'),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        FilledButton.icon(
                          onPressed: (!canScan || _scanning) ? null : _scan,
                          icon: const Icon(Icons.qr_code_scanner_rounded),
                          label: Text(
                            l10n.translate(
                              _scanning
                                  ? 'admin_scanning'
                                  : 'admin_mark_present',
                            ),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        OutlinedButton.icon(
                          onPressed: (!canScan || _scanning)
                              ? null
                              : _openCamera,
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: Text(l10n.translate('scan_with_camera')),
                        ),
                        if (_scanError != null) ...[
                          SizedBox(height: 10.h),
                          AdminInlineBanner(
                            message: localizeAdminError(context, _scanError),
                          ),
                        ],
                        if (_scanResult != null) ...[
                          SizedBox(height: 10.h),
                          AdminFormCard(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      (_scanResult!.studentName ?? '').isEmpty
                                          ? l10n.translate('admin_scan_result')
                                          : _scanResult!.studentName!,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.inkOf(context),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Flexible(
                                    child: AdminStatusLabel(
                                      status: _scanResult!.result,
                                    ),
                                  ),
                                ],
                              ),
                              if ((_scanResult!.className ?? '')
                                  .isNotEmpty) ...[
                                SizedBox(height: 4.h),
                                Text(
                                  _scanResult!.className!,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: AppColors.mutedOf(context),
                                  ),
                                ),
                              ],
                              if ((_scanResult!.message).isNotEmpty) ...[
                                SizedBox(height: 6.h),
                                Text(
                                  localizeAdminError(
                                    context,
                                    _scanResult!.message,
                                  ),
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: AppColors.mutedOf(context),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 16.h),
                    if (_classes.isNotEmpty)
                      DropdownButtonFormField<String>(
                        value: _classId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.translate('admin_class_batch'),
                        ),
                        items: [
                          for (final option in _classes)
                            DropdownMenuItem(
                              value: option.id,
                              child: Text(
                                option.label.isEmpty ? option.id : option.label,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: _selectClass,
                      ),
                    SizedBox(height: 12.h),
                    if (_cardsError != null)
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: AdminInlineBanner(
                          message: localizeAdminError(context, _cardsError),
                          onRetry: _loadCards,
                        ),
                      ),
                    if (_cards.isEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: 16.h),
                        child: Text(
                          l10n.translate('admin_no_qr_cards'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.mutedOf(context),
                          ),
                        ),
                      )
                    else
                      AppGroupedCard(
                        children: [
                          for (final card in _cards)
                            AppListRow(
                              icon: Icons.qr_code_2_rounded,
                              title: card.name.isEmpty
                                  ? l10n.translate('not_available')
                                  : card.name,
                              subtitle: [
                                if ((card.className ?? '').isNotEmpty)
                                  card.className!,
                                if ((card.token ?? '').isNotEmpty) card.token!,
                              ].join(' · '),
                              onTap: () => _openCard(card),
                              alignTrailingWithTitle: true,
                              trailing: canReset
                                  ? IconButton(
                                      tooltip: l10n.translate('admin_reset_qr'),
                                      onPressed: () => _resetQr(card),
                                      icon: const Icon(Icons.refresh_rounded),
                                    )
                                  : null,
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
