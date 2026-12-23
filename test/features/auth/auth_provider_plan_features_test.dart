import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/providers/auth_provider.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_api_helper.dart';
import 'package:pathshala_bondhu/features/auth/data/services/plan_feature_service.dart';
import 'package:pathshala_bondhu/features/leave/data/leave_service.dart';
import 'package:pathshala_bondhu/features/leave/models/leave_models.dart';
import 'package:pathshala_bondhu/features/student_progress/data/progress_service.dart';
import 'package:pathshala_bondhu/features/student_progress/models/progress_models.dart';
import 'package:pathshala_bondhu/features/teacher_attendance/data/teacher_qr_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

class _FakeProgressService extends ProgressService {
  _FakeProgressService() : super(api: AdminApiHelper(dio: Dio()));

  Object? error;

  @override
  Future<ProgressToppersResponse> getToppers({
    String? period,
    String? date,
    int? classId,
  }) async {
    if (error != null) throw error!;
    return const ProgressToppersResponse(
      period: 'day',
      from: '',
      to: '',
      toppers: [],
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('teacher plan checks hide QR and leave when forbidden', () async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'token',
      'user_role': 'teacher',
      'user_id': '5',
      'user_name': 'Teacher',
    });
    final qr = _FakeQrService()
      ..error = const ApiException(
        kind: ApiErrorKind.forbidden,
        message: 'Your plan does not include Smart attendance.',
      );
    final leave = _FakeLeaveService()
      ..teacherError = const ApiException(
        kind: ApiErrorKind.forbidden,
        message: 'Your plan does not include Leave management.',
      );
    final progress = _FakeProgressService()
      ..error = const ApiException(
        kind: ApiErrorKind.forbidden,
        message: 'Your plan does not include Student progress.',
      );
    final prefs = await SharedPreferences.getInstance();
    final provider = AuthProvider(
      prefs,
      planFeatureService: PlanFeatureService(
        qrService: qr,
        leaveService: leave,
        progressService: progress,
      ),
    );
    await provider.authReady;

    await provider.refreshPlanFeatures();

    expect(
      provider.isPlanFeatureAvailable(PlanFeature.smartAttendance),
      isFalse,
    );
    expect(
      provider.isPlanFeatureAvailable(PlanFeature.leaveManagement),
      isFalse,
    );
    expect(
      provider.isPlanFeatureAvailable(PlanFeature.studentProgress),
      isFalse,
    );
    expect(
      provider.planFeatureMessage(PlanFeature.smartAttendance),
      'Your plan does not include Smart attendance.',
    );
  });

  test('parent plan checks hide leave when forbidden', () async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'token',
      'user_role': 'parent',
      'user_id': '21',
      'user_name': 'Parent',
    });
    final leave = _FakeLeaveService()
      ..childError = const ApiException(
        kind: ApiErrorKind.forbidden,
        message: 'Your plan does not include Leave management.',
      );
    final prefs = await SharedPreferences.getInstance();
    final provider = AuthProvider(
      prefs,
      planFeatureService: PlanFeatureService(
        qrService: _FakeQrService(),
        leaveService: leave,
        progressService: _FakeProgressService()
          ..error = const ApiException(
            kind: ApiErrorKind.forbidden,
            message: 'Your plan does not include Student progress.',
          ),
      ),
    );
    await provider.authReady;

    await provider.refreshPlanFeatures();

    expect(
      provider.isPlanFeatureAvailable(PlanFeature.leaveManagement),
      isFalse,
    );
    expect(
      provider.planFeatureMessage(PlanFeature.leaveManagement),
      'Your plan does not include Leave management.',
    );
    expect(
      provider.isPlanFeatureAvailable(PlanFeature.studentProgress),
      isFalse,
    );
  });
}
