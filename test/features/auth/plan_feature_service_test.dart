import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_api_helper.dart';
import 'package:pathshala_bondhu/features/auth/data/services/plan_feature_service.dart';
import 'package:pathshala_bondhu/features/leave/data/leave_service.dart';
import 'package:pathshala_bondhu/features/leave/models/leave_models.dart';
import 'package:pathshala_bondhu/features/teacher_attendance/data/teacher_qr_service.dart';

class _FakeQrService extends TeacherQrService {
  _FakeQrService() : super(api: AdminApiHelper(dio: Dio()));

  Object? error;

  @override
  Future<TeacherQrToday> getToday({bool mine = false}) async {
    if (error != null) throw error!;
    return const TeacherQrToday(total: 0, scans: []);
  }
}

class _FakeLeaveService extends LeaveService {
  _FakeLeaveService() : super(api: AdminApiHelper(dio: Dio()));

  Object? teacherError;
  Object? childError;

  @override
  Future<LeaveCollection> getTeacherLeaves() async {
    if (teacherError != null) throw teacherError!;
    return const LeaveCollection();
  }

  @override
  Future<LeaveCollection> getChildLeaves() async {
    if (childError != null) throw childError!;
    return const LeaveCollection();
  }
}

const _forbidden = ApiException(
  kind: ApiErrorKind.forbidden,
  message: 'Your plan does not include Smart attendance.',
);

void main() {
  test(
    'PlanFeatureService reports a forbidden feature with its message',
    () async {
      final qr = _FakeQrService()..error = _forbidden;
      final service = PlanFeatureService(
        qrService: qr,
        leaveService: _FakeLeaveService(),
      );

      final status = await service.checkSmartAttendance();

      expect(status.available, isFalse);
      expect(status.message, 'Your plan does not include Smart attendance.');
    },
  );

  test(
    'PlanFeatureService keeps features available on non-403 errors',
    () async {
      final qr = _FakeQrService()
        ..error = const ApiException(
          kind: ApiErrorKind.server,
          message: 'Server error',
        );
      final leave = _FakeLeaveService()
        ..teacherError = const ApiException(
          kind: ApiErrorKind.network,
          message: 'No internet connection.',
        );
      final service = PlanFeatureService(qrService: qr, leaveService: leave);

      expect((await service.checkSmartAttendance()).available, isTrue);
      expect((await service.checkTeacherLeave()).available, isTrue);
      expect((await service.checkChildLeave()).available, isTrue);
    },
  );

  test('PlanFeatureService checks parent leave', () async {
    final leave = _FakeLeaveService()
      ..childError = const ApiException(
        kind: ApiErrorKind.forbidden,
        message: 'Your plan does not include Leave management.',
      );
    final service = PlanFeatureService(
      qrService: _FakeQrService(),
      leaveService: leave,
    );

    final status = await service.checkChildLeave();

    expect(status.available, isFalse);
    expect(status.message, 'Your plan does not include Leave management.');
  });
}
