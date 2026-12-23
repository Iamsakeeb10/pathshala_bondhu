import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/localization/app_localizations.dart';
import '../../../shared/utils/scan_feedback_sound.dart';
import '../../../shared/widgets/qr_camera_scanner_screen.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/widgets/app_list_row.dart';
import '../../../shared/widgets/app_refreshable.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/dashboard_widgets.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../../admin/models/admin_v1_models.dart';
import '../../admin/presentation/widgets/admin_form_widgets.dart';
import '../../admin/utils/admin_error_utils.dart';
import '../data/teacher_qr_service.dart';

class TeacherQrScreen extends StatefulWidget {
  final TeacherQrService? service;
  final ScanFeedbackSound? sound;

  const TeacherQrScreen({super.key, this.service, this.sound});

  @override
  State<TeacherQrScreen> createState() => _TeacherQrScreenState();
}

class _TeacherQrScreenState extends State<TeacherQrScreen> {
  late final TeacherQrService _service;
  final TextEditingController _qr = TextEditingController();

  bool _loading = true;
  bool _scanning = false;
  bool _forbidden = false;
  bool _mine = false;
  String? _error;
  String? _scanError;
  AdminScanResult? _scanResult;
  TeacherQrToday? _today;

  /// Increases for each load of today's scans so an older response cannot
  /// replace the result of a newer load.
  int _todayRequest = 0;

  ScanFeedbackSound get _sound => widget.sound ?? ScanFeedbackSound.instance;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? TeacherQrService();
    _loadToday();
  }

  @override
  void dispose() {
    _qr.dispose();
    super.dispose();
  }

  Future<void> _loadToday() async {
    final request = ++_todayRequest;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final today = await _service.getToday(mine: _mine);
      if (!mounted || request != _todayRequest) return;
      setState(() {
        _today = today;
        _forbidden = false;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _todayRequest) return;
      setState(() {
        _forbidden = isAdminApiForbidden(error);
        _error = adminErrorText(error);
        _loading = false;
      });
    }
  }

  Future<void> _scan() async {
    final l10n = AppLocalizations.of(context)!;
    final code = _qr.text.trim();
    if (code.isEmpty) {
      setState(() => _scanError = l10n.translate('qr_code_required'));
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

  /// Sends [code] to `POST /v1/teacher/smart-attendance/scan` and plays the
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
      // Refresh today's scans in the background so the camera can show
      // this result as soon as the scan request returns.
      unawaited(_loadToday());
      return result;
    } catch (error) {
      unawaited(_sound.playError());
      if (!mounted) return null;
      final forbidden = isAdminApiForbidden(error);
      setState(() {
        _scanning = false;
        _scanResult = null;
        if (forbidden) {
          _forbidden = true;
          _error = adminErrorText(error);
        }
        _scanError = localizeAdminError(context, adminErrorText(error));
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
        message: result == null ? (_scanError ?? '') : result.message.trim(),
      );
    }
    if (result == null) {
      return QrCameraScanOutcome(
        success: false,
        title: l10n.translate('admin_scan_result'),
        message: _scanError ?? '',
      );
    }
    final name = (result.studentName ?? '').trim();
    final status = _statusLabel(
      l10n,
      result.result == 'marked' || result.result == 'already'
          ? 'present'
          : result.result,
    );
    final details = [
      if ((result.className ?? '').trim().isNotEmpty) result.className!.trim(),
      if ((result.rollNo ?? '').trim().isNotEmpty)
        '${l10n.translate('roll')} ${result.rollNo!.trim()}',
    ].join(' · ');
    final rawMessage = result.message.trim();
    final message = rawMessage.isNotEmpty
        ? localizeAdminError(context, rawMessage)
        : result.result == 'already'
        ? l10n.translate('scan_already_marked')
        : result.result == 'invalid'
        ? l10n.translate('scan_invalid_card')
        : status;
    return QrCameraScanOutcome(
      success: AudioScanFeedbackSound.isSuccess(result.result),
      title: name.isEmpty ? l10n.translate('admin_scan_result') : name,
      subtitle: details.isEmpty ? null : details,
      message: message,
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

  String _statusLabel(AppLocalizations l10n, String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return l10n.translate('present');
      case 'absent':
        return l10n.translate('absent');
      case 'late':
        return l10n.translate('late');
      case 'leave':
        return l10n.translate('leave');
      case 'excused':
        return l10n.translate('excused');
      case 'marked':
      case 'already':
      case 'already_marked':
        return l10n.translate('present');
      case 'invalid':
        return l10n.translate('scan_invalid_card');
      case 'refused':
        return l10n.translate('admin_scan_refused');
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scans = _today?.scans ?? const <TeacherQrScan>[];
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('qr_attendance'),
            subtitle: l10n.translate('qr_attendance_hint'),
          ),
          Expanded(
            child: _loading && scans.isEmpty
                ? LoadingShimmer.alignedList(itemCount: 5)
                : _forbidden
                ? AppRefreshable(
                    onRefresh: _loadToday,
                    child: ErrorState(
                      icon: Icons.lock_outline,
                      message: _error ?? l10n.translate('qr_not_available'),
                      onRetry: _loadToday,
                    ),
                  )
                : _error != null && _today == null
                ? AppRefreshable(
                    onRefresh: _loadToday,
                    child: ErrorState(
                      message: localizeAdminError(context, _error),
                      onRetry: _loadToday,
                      icon: Icons.wifi_off_rounded,
                    ),
                  )
                : AppRefreshable(
                    onRefresh: _loadToday,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            decoration: dashboardCardDecoration(context),
                            padding: EdgeInsets.all(16.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.translate('scan_qr_code'),
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.inkOf(context),
                                  ),
                                ),
                                SizedBox(height: 12.h),
                                CustomTextField(
                                  controller: _qr,
                                  hint: l10n.translate('qr_code_hint'),
                                  onChanged: (_) {
                                    if (_scanError != null) {
                                      setState(() => _scanError = null);
                                    }
                                  },
                                ),
                                SizedBox(height: 12.h),
                                CustomButton(
                                  text: l10n.translate('scan'),
                                  icon: Icons.qr_code_scanner,
                                  isLoading: _scanning,
                                  onPressed: _scanning ? () {} : _scan,
                                ),
                                SizedBox(height: 12.h),
                                CustomButton(
                                  text: l10n.translate('scan_with_camera'),
                                  icon: Icons.photo_camera_outlined,
                                  isOutlined: true,
                                  onPressed: _scanning ? () {} : _openCamera,
                                ),
                                if (_scanError != null) ...[
                                  SizedBox(height: 10.h),
                                  Text(
                                    _scanError!,
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: AppColors.error,
                                    ),
                                  ),
                                ],
                                if (_scanResult != null) ...[
                                  SizedBox(height: 12.h),
                                  _ScanResultCard(
                                    result: _scanResult!,
                                    statusLabel: _statusLabel(
                                      l10n,
                                      _scanResult!.result == 'marked' ||
                                              _scanResult!.result == 'already'
                                          ? 'present'
                                          : _scanResult!.result,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(height: 20.h),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.translate('todays_scans'),
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.inkOf(context),
                                  ),
                                ),
                              ),
                              ChoiceChip(
                                label: Text(l10n.translate('my_scans')),
                                selected: _mine,
                                onSelected: (value) {
                                  if (_mine == value) return;
                                  setState(() => _mine = value);
                                  _loadToday();
                                },
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          if (_error != null && !_forbidden)
                            Padding(
                              padding: EdgeInsets.only(bottom: 8.h),
                              child: Text(
                                localizeAdminError(context, _error),
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          if (scans.isEmpty)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 32.h),
                              child: EmptyState(
                                icon: Icons.qr_code_2_outlined,
                                message: l10n.translate('no_scans_today'),
                              ),
                            )
                          else
                            AppGroupedCard(
                              children: [
                                for (final scan in scans)
                                  AppListRow(
                                    icon: Icons.person_outline,
                                    title: scan.studentName.isEmpty
                                        ? '—'
                                        : scan.studentName,
                                    subtitle: [
                                      if ((scan.className ?? '').isNotEmpty)
                                        scan.className!,
                                      if ((scan.rollNo ?? '').isNotEmpty)
                                        '${l10n.translate('roll')} ${scan.rollNo}',
                                      if (formatTeacherQrTime(
                                        scan.markedAt,
                                      ).isNotEmpty)
                                        formatTeacherQrTime(scan.markedAt),
                                      if ((scan.markedBy ?? '').isNotEmpty)
                                        scan.markedBy!,
                                    ].join(' · '),
                                    trailing: AppStatusChip(
                                      label: _statusLabel(l10n, scan.status),
                                      positive:
                                          scan.status.toLowerCase() ==
                                          'present',
                                    ),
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

class _ScanResultCard extends StatelessWidget {
  final AdminScanResult result;
  final String statusLabel;

  const _ScanResultCard({required this.result, required this.statusLabel});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final marked = result.result == 'marked' || result.result == 'already';
    final color = marked ? AppColors.primary : AppColors.error;
    final rawMessage = result.message.trim();
    final message = rawMessage.isNotEmpty
        ? localizeAdminError(context, rawMessage)
        : result.result == 'already'
        ? l10n.translate('scan_already_marked')
        : result.result == 'invalid'
        ? l10n.translate('scan_invalid_card')
        : statusLabel;
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(
            marked ? Icons.check_circle_outline : Icons.error_outline,
            color: color,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (result.studentName != null &&
                    result.studentName!.isNotEmpty)
                  Text(
                    [
                      result.studentName!,
                      if ((result.className ?? '').isNotEmpty)
                        result.className!,
                      if ((result.rollNo ?? '').isNotEmpty)
                        '${l10n.translate('roll')} ${result.rollNo}',
                    ].join(' · '),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.inkOf(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
