import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/providers/header_theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('defaults to fixed noon regardless of the clock', () {
    final provider = HeaderThemeProvider()
      ..clock = () => DateTime(2026, 1, 1, 20);

    expect(provider.preference, DashboardHeaderPreference.afternoon);
    expect(provider.resolve(), DashboardHeaderPeriod.afternoon);
  });

  test('auto follows the clock for morning, afternoon, and evening', () async {
    final provider = HeaderThemeProvider();
    await provider.setPreference(DashboardHeaderPreference.auto);

    provider.clock = () => DateTime(2026, 1, 1, 9);
    expect(provider.resolve(), DashboardHeaderPeriod.morning);

    provider.clock = () => DateTime(2026, 1, 1, 13);
    expect(provider.resolve(), DashboardHeaderPeriod.afternoon);

    provider.clock = () => DateTime(2026, 1, 1, 20);
    expect(provider.resolve(), DashboardHeaderPeriod.evening);
  });

  test('fixed preference overrides the clock', () async {
    final provider = HeaderThemeProvider()
      ..clock = () => DateTime(2026, 1, 1, 20);

    expect(provider.resolve(), DashboardHeaderPeriod.afternoon);

    await provider.setPreference(DashboardHeaderPreference.morning);
    expect(provider.resolve(), DashboardHeaderPeriod.morning);
  });

  test('saved preference is restored on initialize', () async {
    SharedPreferences.setMockInitialValues({
      'dashboard_header_preference': 'evening',
    });
    final provider = HeaderThemeProvider();

    await provider.initialize();

    expect(provider.preference, DashboardHeaderPreference.evening);
    expect(provider.resolve(), DashboardHeaderPeriod.evening);
  });

  test('unknown saved preference falls back to noon', () async {
    SharedPreferences.setMockInitialValues({
      'dashboard_header_preference': 'sunrise',
    });
    final provider = HeaderThemeProvider();

    await provider.initialize();

    expect(provider.preference, DashboardHeaderPreference.afternoon);
  });
}
