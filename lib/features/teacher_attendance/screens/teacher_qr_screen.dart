import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/localization/app_localizations.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/widgets/app_list_row.dart';
import '../../../shared/widgets/app_refreshable.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/dashboard_widgets.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../../admin/models/admin_v1_models.dart';
import '../../admin/presentation/widgets/admin_form_widgets.dart';
import '../../admin/utils/admin_error_utils.dart';
import '../data/teacher_qr_service.dart';

class TeacherQrScreen extends StatefulWidget {
  final TeacherQrService? service;

  const TeacherQrScreen({super.key, this.service});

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
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final today = await _service.getToday(mine: _mine);
      if (!mounted) return;
      setState(() {
        _today = today;
        _forbidden = false;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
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
      return;
    }
    setState(() {
      _scanning = true;
      _scanError = null;
      _scanResult = null;
    });
    try {
      final result = await _service.scan(code);
      if (!mounted) return;
      setState(() {
        _scanning = false;
        _scanResult = result;
        _qr.clear();
      });
      await _loadToday();
    } catch (error) {
      if (!mounted) return;
      final forbidden = isAdminApiForbidden(error);
      setState(() {
        _scanning = false;
        if (forbidden) {
          _forbidden = true;
          _error = adminErrorText(error);
        }
        _scanError = localizeAdminError(context, adminErrorText(error));
      });
    }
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
          CustomAppBar(title: l10n.translate('qr_attendance')),
          Expanded(
            child: _loading && scans.isEmpty
                ? Padding(
                    padding: EdgeInsets.all(16.w),
                    child: LoadingShimmer.list(itemCount: 5),
                  )
                : _forbidden
                ? EmptyState(
                    icon: Icons.lock_outline,
                    message: _error ?? l10n.translate('qr_not_available'),
                    actionLabel: l10n.translate('retry'),
                    onAction: _loadToday,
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
                                      if ((scan.markedAt ?? '').isNotEmpty)
                                        scan.markedAt!,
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
    final message = result.message.isNotEmpty
        ? result.message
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
