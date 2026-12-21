import '../../../../core/network/api_exception.dart';
import '../../../leave/data/leave_service.dart';
import '../../../teacher_attendance/data/teacher_qr_service.dart';

enum PlanFeature { smartAttendance, leaveManagement }

class PlanFeatureStatus {
  final bool available;
  final String? message;

  const PlanFeatureStatus({required this.available, this.message});

  static const PlanFeatureStatus allowed = PlanFeatureStatus(available: true);
}

/// Checks whether the school's plan includes features that teacher and parent
/// endpoints gate with `403` (Smart attendance and Leave management).
class PlanFeatureService {
  final TeacherQrService _qrService;
  final LeaveService _leaveService;

  PlanFeatureService({TeacherQrService? qrService, LeaveService? leaveService})
    : _qrService = qrService ?? TeacherQrService(),
      _leaveService = leaveService ?? LeaveService();

  Future<PlanFeatureStatus> checkSmartAttendance() {
    return _check(() async {
      await _qrService.getToday(mine: true);
    });
  }

  Future<PlanFeatureStatus> checkTeacherLeave() {
    return _check(() async {
      await _leaveService.getTeacherLeaves();
    });
  }

  Future<PlanFeatureStatus> checkChildLeave() {
    return _check(() async {
      await _leaveService.getChildLeaves();
    });
  }

  Future<PlanFeatureStatus> _check(Future<void> Function() call) async {
    try {
      await call();
      return PlanFeatureStatus.allowed;
    } on ApiException catch (error) {
      if (error.isForbidden) {
        return PlanFeatureStatus(available: false, message: error.message);
      }
      return PlanFeatureStatus.allowed;
    } catch (_) {
      return PlanFeatureStatus.allowed;
    }
  }
}
