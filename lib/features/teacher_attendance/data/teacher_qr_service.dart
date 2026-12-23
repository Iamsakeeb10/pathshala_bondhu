import '../../admin/data/services/admin_api_helper.dart';
import '../../../core/network/api_exception.dart';
import '../../admin/models/admin_json.dart';
import '../../admin/models/admin_v1_models.dart';
import '../../../core/network/api_endpoints.dart';

class TeacherQrScan {
  final String studentName;
  final String? className;
  final String? rollNo;
  final String status;
  final String? markedAt;
  final String? markedBy;
  final String? source;
  final Map<String, dynamic> raw;

  const TeacherQrScan({
    required this.studentName,
    this.className,
    this.rollNo,
    required this.status,
    this.markedAt,
    this.markedBy,
    this.source,
    this.raw = const {},
  });

  factory TeacherQrScan.fromJson(Map<String, dynamic> json) {
    final student = json['student'] is Map
        ? AdminJson.map(json['student'])
        : json;
    return TeacherQrScan(
      studentName:
          AdminJson.firstString(json, const ['name', 'student_name']) ??
          AdminJson.firstString(student, const ['name', 'student_name']) ??
          '',
      className:
          AdminJson.firstString(json, const ['class', 'class_name']) ??
          AdminJson.firstString(student, const ['class', 'class_name']),
      rollNo:
          AdminJson.firstString(json, const ['roll_no', 'roll']) ??
          AdminJson.firstString(student, const ['roll_no', 'roll']),
      status: AdminJson.firstString(json, const ['status']) ?? 'present',
      markedAt: AdminJson.firstString(json, const ['marked_at', 'time']),
      markedBy: AdminJson.firstString(json, const [
        'marked_by',
        'marked_by_name',
      ]),
      source: AdminJson.firstString(json, const ['source']),
      raw: json,
    );
  }
}

class TeacherQrToday {
  final String? date;
  final int total;
  final List<TeacherQrScan> scans;

  const TeacherQrToday({this.date, required this.total, required this.scans});
}

/// Formats a scan timestamp as Bangladesh local time on a 12-hour clock.
String formatTeacherQrTime(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return '';
  final parsed = DateTime.tryParse(text);
  int hour;
  int minute;
  if (parsed != null) {
    final dhaka = parsed.isUtc ? parsed.add(const Duration(hours: 6)) : parsed;
    hour = dhaka.hour;
    minute = dhaka.minute;
  } else {
    final match = RegExp(
      r'(\d{1,2})[:.](\d{2})(?:[:.]\d{2})?(?:\s*([ap])\.?\s*m\.?)?',
      caseSensitive: false,
    ).firstMatch(text);
    if (match == null) return text;
    hour = int.parse(match.group(1)!);
    minute = int.parse(match.group(2)!);
    if (minute > 59 || hour > 23) return text;
    final period = match.group(3)?.toLowerCase();
    if (period == 'p' && hour < 12) hour += 12;
    if (period == 'a' && hour == 12) hour = 0;
  }
  final displayHour = hour % 12 == 0 ? 12 : hour % 12;
  final period = hour >= 12 ? 'PM' : 'AM';
  return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
}

class TeacherQrService {
  final AdminApiHelper _api;

  TeacherQrService({AdminApiHelper? api}) : _api = api ?? AdminApiHelper();

  Future<AdminScanResult> scan(String qr) async {
    try {
      final payload = await _api.postJson(
        ApiEndpoints.teacherSmartAttendanceScan,
        data: {'qr': qr.trim()},
      );
      return AdminScanResult.fromJson(AdminJson.map(payload));
    } on ApiException catch (error) {
      if (error.kind == ApiErrorKind.notFound) {
        return AdminScanResult(
          result: 'invalid',
          message: error.message.trim().isEmpty
              ? 'Invalid QR card.'
              : error.message,
        );
      }
      rethrow;
    }
  }

  Future<TeacherQrToday> getToday({bool mine = false}) async {
    final payload = await _api.get(
      ApiEndpoints.teacherSmartAttendanceToday,
      queryParameters: {if (mine) 'mine': 1},
    );
    final root = AdminJson.map(payload);
    final list = AdminJson.mapList(root['scans'] ?? payload);
    final scans = list.map(TeacherQrScan.fromJson).toList(growable: false);
    return TeacherQrToday(
      date: AdminJson.firstString(root, const ['date']),
      total: AdminJson.integer(root['total']) ?? scans.length,
      scans: scans,
    );
  }
}
