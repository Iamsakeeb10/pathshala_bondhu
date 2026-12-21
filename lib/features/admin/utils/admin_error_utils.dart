import '../../../core/network/api_exception.dart';

bool isAdminApiForbidden(Object error) =>
    error is ApiException && error.isForbidden;

String adminErrorText(Object error) =>
    error is ApiException ? error.message : error.toString();
