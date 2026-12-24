import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../localization/app_localizations.dart';
import '../localization/ui_message_localizer.dart';
import '../utils/app_colors.dart';
import 'custom_appbar.dart';
import 'custom_button.dart';

/// Whether the scanner can flip between the front and back cameras.
bool qrCameraCanSwitchFacing({
  required bool hasError,
  required int? availableCameras,
  required CameraFacing cameraDirection,
}) {
  if (hasError) return false;
  if (availableCameras != null && availableCameras < 2) return false;
  return cameraDirection == CameraFacing.front ||
      cameraDirection == CameraFacing.back;
}

/// Result shown over the camera after one QR attendance scan.
class QrCameraScanOutcome {
  final bool success;
  final String title;
  final String message;
  final String? subtitle;

  const QrCameraScanOutcome({
    required this.success,
    required this.title,
    required this.message,
    this.subtitle,
  });
}

/// Submits the text decoded from a QR code and returns the result to display.
typedef QrCameraScanHandler = Future<QrCameraScanOutcome> Function(String code);

/// Decides which camera detections should be submitted.
///
/// Detections are ignored while a request is running. After it finishes, the
/// same code is ignored while it stays in view, and again until [cooldown] has
/// passed since it was last seen. A different code is accepted immediately.
class QrScanDuplicateGuard {
  final Duration cooldown;

  bool _busy = false;
  String? _lastCode;
  DateTime? _lastSeen;

  QrScanDuplicateGuard({this.cooldown = const Duration(seconds: 3)});

  bool get isBusy => _busy;

  /// Returns true when [code] should be submitted at [now].
  bool accept(String code, DateTime now) {
    if (_busy) return false;
    final lastSeen = _lastSeen;
    if (_lastCode == code &&
        lastSeen != null &&
        now.difference(lastSeen) < cooldown) {
      _lastSeen = now;
      return false;
    }
    _lastCode = code;
    _lastSeen = now;
    _busy = true;
    return true;
  }

  /// Marks the current request as finished at [now].
  void finish(DateTime now) {
    _busy = false;
    _lastSeen = now;
  }
}

/// Full-screen camera scanner for student ID-card QR codes.
///
/// The camera stays open after each scan so the next card can be scanned.
/// Front and back cameras can be switched while scanning. Closing the screen
/// returns to manual QR entry.
class QrCameraScannerScreen extends StatefulWidget {
  final QrCameraScanHandler onScan;
  final MobileScannerController? controller;

  const QrCameraScannerScreen({
    super.key,
    required this.onScan,
    this.controller,
  });

  @override
  State<QrCameraScannerScreen> createState() => _QrCameraScannerScreenState();
}

class _QrCameraScannerScreenState extends State<QrCameraScannerScreen>
    with WidgetsBindingObserver {
  late final MobileScannerController _controller;
  late final bool _ownsController;
  final QrScanDuplicateGuard _guard = QrScanDuplicateGuard();

  bool _processing = false;
  bool _switchingCamera = false;
  QrCameraScanOutcome? _outcome;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ??
        MobileScannerController(
          formats: const [BarcodeFormat.qrCode],
          detectionSpeed: DetectionSpeed.normal,
        );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_ownsController) {
      unawaited(_controller.dispose());
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_controller.value.hasCameraPermission) return;
    switch (state) {
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        unawaited(_controller.stop().catchError((_) {}));
        break;
      case AppLifecycleState.resumed:
        unawaited(_controller.start().catchError((_) {}));
    }
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    String? code;
    for (final barcode in capture.barcodes) {
      final value = (barcode.rawValue ?? barcode.displayValue ?? '').trim();
      if (value.isNotEmpty) {
        code = value;
        break;
      }
    }
    if (code == null || !mounted) return;
    if (!_guard.accept(code, DateTime.now())) return;

    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _processing = true;
      _outcome = null;
    });

    QrCameraScanOutcome outcome;
    try {
      outcome = await widget.onScan(code);
    } catch (error) {
      if (!mounted) return;
      outcome = QrCameraScanOutcome(
        success: false,
        title: l10n.translate('admin_scan_result'),
        message: localizeUiMessage(context, error.toString()),
      );
    }

    _guard.finish(DateTime.now());
    if (!mounted) return;
    setState(() {
      _processing = false;
      _outcome = outcome;
    });
  }

  Future<void> _toggleTorch() async {
    try {
      await _controller.toggleTorch();
    } catch (_) {
      // Flashlight may be unavailable on this device.
    }
  }

  /// Flips between the front and back cameras when both are available.
  Future<void> _switchCamera() async {
    if (_switchingCamera) return;
    if (!qrCameraCanSwitchFacing(
      hasError: _controller.value.error != null,
      availableCameras: _controller.value.availableCameras,
      cameraDirection: _controller.value.cameraDirection,
    )) {
      return;
    }
    setState(() => _switchingCamera = true);
    try {
      await _controller.switchCamera();
    } catch (_) {
      // Camera switch may be unavailable on this device.
    } finally {
      if (mounted) setState(() => _switchingCamera = false);
    }
  }

  void _close() => Navigator.of(context).pop();

  Widget _cameraError(BuildContext context, MobileScannerException error) {
    final l10n = AppLocalizations.of(context)!;
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 28.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                denied
                    ? Icons.no_photography_outlined
                    : Icons.videocam_off_outlined,
                color: Colors.white,
                size: 48.sp,
              ),
              SizedBox(height: 16.h),
              Text(
                l10n.translate(
                  denied
                      ? 'qr_camera_permission_denied'
                      : 'qr_camera_unavailable',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 15.sp),
              ),
              SizedBox(height: 20.h),
              CustomButton(
                text: l10n.translate('qr_enter_code_manually'),
                icon: Icons.keyboard_outlined,
                isOutlined: true,
                textColor: Colors.white,
                onPressed: _close,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scanFrame() {
    return IgnorePointer(
      child: Center(
        child: Container(
          width: 240.w,
          height: 240.w,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 2.5),
            borderRadius: BorderRadius.circular(20.r),
          ),
        ),
      ),
    );
  }

  Widget _resultPanel(AppLocalizations l10n) {
    final outcome = _outcome;
    final color = outcome == null
        ? AppColors.primary
        : outcome.success
        ? AppColors.primary
        : AppColors.error;
    final subtitle = outcome?.subtitle?.trim() ?? '';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16.w,
        16.h,
        16.w,
        16.h + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_processing)
            Row(
              children: [
                SizedBox(
                  width: 20.w,
                  height: 20.w,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12.w),
                Text(
                  l10n.translate('admin_scanning'),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
              ],
            )
          else if (outcome == null)
            Text(
              l10n.translate('qr_point_camera_at_card'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.mutedOf(context),
              ),
            )
          else
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    outcome.success
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    color: color,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          outcome.title,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.inkOf(context),
                          ),
                        ),
                        if (subtitle.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.mutedOf(context),
                            ),
                          ),
                        ],
                        if (outcome.message.trim().isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Text(
                            outcome.message,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.inkOf(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('scan_with_camera'),
            onBackPressed: _close,
            leading: AppBarCircleButton(
              icon: Icons.close_rounded,
              tooltip: l10n.translate('close'),
              onTap: _close,
            ),
            actions: [
              ValueListenableBuilder<MobileScannerState>(
                valueListenable: _controller,
                builder: (context, state, _) {
                  final canSwitch =
                      !_switchingCamera &&
                      qrCameraCanSwitchFacing(
                        hasError: state.error != null,
                        availableCameras: state.availableCameras,
                        cameraDirection: state.cameraDirection,
                      );
                  return AppBarCircleButton(
                    icon: Icons.cameraswitch_rounded,
                    tooltip: l10n.translate('qr_switch_camera'),
                    onTap: canSwitch ? _switchCamera : () {},
                  );
                },
              ),
              ValueListenableBuilder<MobileScannerState>(
                valueListenable: _controller,
                builder: (context, state, _) {
                  final unavailable =
                      state.torchState == TorchState.unavailable ||
                      state.error != null;
                  final on = state.torchState == TorchState.on;
                  return AppBarCircleButton(
                    icon: on ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                    tooltip: l10n.translate('qr_flashlight'),
                    onTap: unavailable ? () {} : _toggleTorch,
                  );
                },
              ),
            ],
          ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: _onDetect,
                  errorBuilder: _cameraError,
                  overlayBuilder: (context, constraints) => _scanFrame(),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: _resultPanel(l10n),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
