import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Time-of-day look used by the dashboard header.
enum DashboardHeaderPeriod { morning, afternoon, evening }

/// User preference for the dashboard header look.
///
/// [auto] follows the clock; the other values keep one look all day.
enum DashboardHeaderPreference { auto, morning, afternoon, evening }

/// Resolves the time-of-day header look for [now].
DashboardHeaderPeriod dashboardHeaderPeriodFor(DateTime now) {
  if (now.hour < 12) return DashboardHeaderPeriod.morning;
  if (now.hour < 17) return DashboardHeaderPeriod.afternoon;
  return DashboardHeaderPeriod.evening;
}

/// Stores the chosen home header look so parent, teacher, and admin homes
/// keep the same preference across launches.
class HeaderThemeProvider extends ChangeNotifier {
  static const String _preferenceKey = 'dashboard_header_preference';

  DashboardHeaderPreference _preference = DashboardHeaderPreference.afternoon;

  /// Clock used by [resolve]; replaceable for tests.
  DateTime Function() clock = DateTime.now;

  DashboardHeaderPreference get preference => _preference;

  /// Loads the saved preference from [SharedPreferences].
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = _parse(prefs.getString(_preferenceKey));
    if (saved != _preference) {
      _preference = saved;
      notifyListeners();
    }
  }

  /// Saves [preference] and notifies listeners.
  Future<void> setPreference(DashboardHeaderPreference preference) async {
    if (_preference == preference) return;
    _preference = preference;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_preferenceKey, preference.name);
  }

  /// Returns the look to render: the fixed choice, or the time of day for
  /// [DashboardHeaderPreference.auto].
  DashboardHeaderPeriod resolve() {
    switch (_preference) {
      case DashboardHeaderPreference.morning:
        return DashboardHeaderPeriod.morning;
      case DashboardHeaderPreference.afternoon:
        return DashboardHeaderPeriod.afternoon;
      case DashboardHeaderPreference.evening:
        return DashboardHeaderPeriod.evening;
      case DashboardHeaderPreference.auto:
        return dashboardHeaderPeriodFor(clock());
    }
  }

  static DashboardHeaderPreference _parse(String? value) {
    for (final preference in DashboardHeaderPreference.values) {
      if (preference.name == value) return preference;
    }
    return DashboardHeaderPreference.afternoon;
  }
}
