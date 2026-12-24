import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pathshala_bondhu/shared/utils/scan_feedback_sound.dart';
import 'package:pathshala_bondhu/shared/widgets/qr_camera_scanner_screen.dart';

void main() {
  group('scan feedback sound', () {
    test('only a newly marked scan is a success', () {
      expect(AudioScanFeedbackSound.isSuccess('marked'), isTrue);
      expect(AudioScanFeedbackSound.isSuccess(' Marked '), isTrue);
      expect(AudioScanFeedbackSound.isSuccess('already'), isFalse);
      expect(AudioScanFeedbackSound.isSuccess('already_marked'), isFalse);
      expect(AudioScanFeedbackSound.isSuccess('invalid'), isFalse);
      expect(AudioScanFeedbackSound.isSuccess('refused'), isFalse);
    });
  });

  group('camera duplicate guard', () {
    test('ignores detections while a request is running', () {
      final guard = QrScanDuplicateGuard();
      final start = DateTime(2026, 12, 22, 8);

      expect(guard.accept('card-a', start), isTrue);
      expect(guard.accept('card-b', start), isFalse);
      expect(guard.isBusy, isTrue);
    });

    test('ignores the same card while it stays in view', () {
      final guard = QrScanDuplicateGuard(cooldown: const Duration(seconds: 3));
      var now = DateTime(2026, 12, 22, 8);

      expect(guard.accept('card-a', now), isTrue);
      guard.finish(now);

      for (var i = 0; i < 5; i++) {
        now = now.add(const Duration(seconds: 2));
        expect(guard.accept('card-a', now), isFalse);
      }
    });

    test('accepts a different card immediately after a request finishes', () {
      final guard = QrScanDuplicateGuard();
      final now = DateTime(2026, 12, 22, 8);

      expect(guard.accept('card-a', now), isTrue);
      guard.finish(now);
      expect(guard.accept('card-b', now), isTrue);
    });

    test(
      'accepts the same card again after it leaves view for the cooldown',
      () {
        final guard = QrScanDuplicateGuard(
          cooldown: const Duration(seconds: 3),
        );
        final now = DateTime(2026, 12, 22, 8);

        expect(guard.accept('card-a', now), isTrue);
        guard.finish(now);
        expect(
          guard.accept('card-a', now.add(const Duration(seconds: 4))),
          isTrue,
        );
      },
    );
  });

  group('camera facing switch', () {
    test('allows switching when both cameras are available', () {
      expect(
        qrCameraCanSwitchFacing(
          hasError: false,
          availableCameras: 2,
          cameraDirection: CameraFacing.back,
        ),
        isTrue,
      );
      expect(
        qrCameraCanSwitchFacing(
          hasError: false,
          availableCameras: null,
          cameraDirection: CameraFacing.front,
        ),
        isTrue,
      );
    });

    test('blocks switching when only one camera is available', () {
      expect(
        qrCameraCanSwitchFacing(
          hasError: false,
          availableCameras: 1,
          cameraDirection: CameraFacing.back,
        ),
        isFalse,
      );
    });

    test('blocks switching when the camera is unavailable', () {
      expect(
        qrCameraCanSwitchFacing(
          hasError: true,
          availableCameras: 2,
          cameraDirection: CameraFacing.back,
        ),
        isFalse,
      );
      expect(
        qrCameraCanSwitchFacing(
          hasError: false,
          availableCameras: 2,
          cameraDirection: CameraFacing.unknown,
        ),
        isFalse,
      );
    });
  });
}
