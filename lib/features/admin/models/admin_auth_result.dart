import 'admin_session.dart';

class AdminLoginResult {
  final String token;
  final AdminSession session;

  const AdminLoginResult({required this.token, required this.session});
}

enum AdminDeviceTokenStatus { registered, forbidden, skipped, failed }

class AdminDeviceTokenResult {
  final AdminDeviceTokenStatus status;
  final String? message;
  final String? feature;

  const AdminDeviceTokenResult({
    required this.status,
    this.message,
    this.feature,
  });

  const AdminDeviceTokenResult.registered()
    : status = AdminDeviceTokenStatus.registered,
      message = null,
      feature = null;

  const AdminDeviceTokenResult.skipped()
    : status = AdminDeviceTokenStatus.skipped,
      message = null,
      feature = null;

  bool get isRegistered => status == AdminDeviceTokenStatus.registered;

  bool get isForbidden => status == AdminDeviceTokenStatus.forbidden;

  bool get shouldReport =>
      status == AdminDeviceTokenStatus.forbidden ||
      status == AdminDeviceTokenStatus.failed;
}
