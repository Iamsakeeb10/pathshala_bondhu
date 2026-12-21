import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('caches the newest FCM token locally across logout', () async {
    expect(await TokenStorage.getFcmToken(), isNull);

    await TokenStorage.saveFcmToken('fcm-token-1');
    expect(await TokenStorage.getFcmToken(), 'fcm-token-1');

    await TokenStorage.saveFcmToken('fcm-token-2');
    expect(await TokenStorage.getFcmToken(), 'fcm-token-2');

    await TokenStorage.clearAll();
    expect(await TokenStorage.getFcmToken(), 'fcm-token-2');
  });
}
