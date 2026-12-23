import '../models/admin_session.dart';

enum AdminAction { view, create, edit, delete }

class AdminFeatures {
  final Set<String> values;

  AdminFeatures(Iterable<String> features)
    : values = Set.unmodifiable(
        features
            .map((feature) => feature.trim())
            .where((feature) => feature.isNotEmpty),
      );

  bool has(String feature) => values.contains(feature);

  bool hasAny(Iterable<String> featureNames) =>
      featureNames.any(values.contains);

  bool matchesAny(Iterable<String> candidates) {
    final expected = candidates
        .map(_normalizeKey)
        .where((key) => key.isNotEmpty);
    if (expected.isEmpty) return false;
    final actual = values.map(_normalizeKey).toSet();
    return expected.any(actual.contains);
  }
}

class AdminPermissions {
  static const Set<String> _writeActions = {'create', 'edit', 'delete'};

  final Map<String, Set<String>> _permissions;

  AdminPermissions(Map<String, Set<String>> permissions)
    : _permissions = {
        for (final entry in permissions.entries)
          entry.key: Set.unmodifiable(entry.value),
      };

  Set<String> actionsFor(String moduleKey) =>
      _permissions[moduleKey] ?? const <String>{};

  bool allows(String moduleKey, AdminAction action) {
    final actions = _permissions[moduleKey];
    if (actions == null || actions.isEmpty) return false;
    if (actions.contains(action.name)) return true;
    return action == AdminAction.view && actions.any(_writeActions.contains);
  }

  bool allowsAny(String moduleKey) => actionsFor(moduleKey).isNotEmpty;

  bool matchesModule(Iterable<String> moduleCandidates, AdminAction action) {
    final candidates = moduleCandidates.map(_normalizeKey).toSet();
    for (final entry in _permissions.entries) {
      if (!candidates.contains(_normalizeKey(entry.key))) continue;
      if (allows(entry.key, action)) return true;
    }
    return false;
  }

  Iterable<String> get modules => _permissions.keys;
}

class AdminAccessPolicy {
  final AdminSession session;

  const AdminAccessPolicy(this.session);

  AdminFeatures get features => AdminFeatures(session.features);

  AdminPermissions? get permissions {
    final access = session.access;
    if (access == null) return null;
    return AdminPermissions(access.permissions);
  }

  bool hasFeature(String feature) => session.features.contains(feature);

  bool get canSeeFinance => session.canSeeFinance;

  bool can(String moduleKey, AdminAction action) {
    if (session.access == null) return true;
    return permissions!.allows(moduleKey, action);
  }

  bool canViewModule(String moduleKey) => can(moduleKey, AdminAction.view);

  bool canOpenModule(String moduleKey, {String? feature, String? route}) {
    if (feature != null && !hasFeature(feature)) return false;
    if (!canViewModule(moduleKey)) return false;
    if (route != null && isRouteDenied(route)) return false;
    return true;
  }

  bool get canViewStudents {
    return _canAccessArea(
      modules: const [
        'students',
        'students_admissions',
        'students & admissions',
        'admissions',
      ],
      menuFragments: const ['/students', '/admissions'],
    );
  }

  bool get canViewParents {
    if (!_hasFeature(const [
      'parents',
      'parent',
      'parent_management',
      'Parent management',
    ])) {
      return false;
    }
    return _canAccessArea(
      modules: const [
        'parents',
        'parent',
        'parent_management',
        'parentmanagement',
        'parent management',
      ],
      menuFragments: const ['/parents'],
    );
  }

  bool get canViewTeachers {
    return _canAccessArea(
      modules: const ['teachers', 'teacher'],
      menuFragments: const ['/teachers'],
    );
  }

  bool get canViewStudentAttendance {
    return _canAccessArea(
      modules: const [
        'student_attendance',
        'studentattendance',
        'attendance',
        'student attendance',
      ],
      features: const ['student_attendance', 'Student attendance'],
      menuFragments: const ['/student-attendance'],
    );
  }

  bool get canViewTeacherAttendance {
    return _canAccessArea(
      modules: const [
        'teacher_attendance',
        'teacherattendance',
        'attendance',
        'teacher attendance',
      ],
      features: const ['teacher_attendance', 'Teacher attendance'],
      menuFragments: const ['/teacher-attendance'],
    );
  }

  bool get canViewFees {
    return _canAccessArea(
      modules: const [
        'fee_collection',
        'feecollection',
        'fees',
        'fee',
        'monthly_fees',
        'monthlyfees',
        'fee collection',
      ],
      features: const ['fee_collection', 'Fee collection', 'fees'],
      menuFragments: const [
        '/monthly-fees',
        '/fee-collection',
        '/fees',
        '/fee-types',
      ],
      finance: true,
    );
  }

  bool get canViewIncomeExpense {
    return _canAccessArea(
      modules: const [
        'expenses_finance',
        'expensesfinance',
        'expenses',
        'finances',
        'finance',
        'income_expense',
        'accounting',
        'expenses & finance',
      ],
      features: const [
        'expenses_finance',
        'Expenses & finance',
        'expenses',
        'finance',
      ],
      menuFragments: const ['/expenses', '/finances', '/income', '/accounting'],
      finance: true,
    );
  }

  bool get canViewLeaves {
    return _canAccessArea(
      modules: const [
        'leave_management',
        'leavemanagement',
        'leaves',
        'leave',
        'leave management',
      ],
      features: const ['leave_management', 'Leave management'],
      menuFragments: const ['/leaves', '/leave'],
    );
  }

  bool get canViewStudentProgress {
    return _canAccessArea(
      modules: const [
        'student_progress',
        'studentprogress',
        'student progress',
        'progress',
      ],
      features: const ['student_progress', 'Student progress'],
      menuFragments: const ['/student-progress'],
    );
  }

  bool isMenuLinkAllowed(String path) {
    final normalized = normalizeAdminPath(path);
    if (normalized.isEmpty) return true;
    if (isRouteDenied(normalized)) return false;

    final rule = _ruleForPath(normalized);
    if (rule == null) return true;

    if (rule.finance && !canSeeFinance) return false;
    if (session.access != null &&
        !_hasPermission(rule.modules, AdminAction.view)) {
      return false;
    }
    if (rule.features.isNotEmpty && !_hasFeature(rule.features)) {
      return false;
    }
    return true;
  }

  bool isRouteDenied(String path) {
    final normalized = normalizeAdminPath(path);
    if (normalized.isEmpty) return false;

    final deniedRoutes = session.access?.deniedRoutes ?? const <String>[];
    for (final deniedRoute in deniedRoutes) {
      final denied = normalizeAdminPath(deniedRoute);
      if (denied.isEmpty) continue;
      if (normalized == denied || normalized.startsWith('$denied/')) {
        return true;
      }
    }
    return false;
  }

  List<AdminMenuItem> filterMenu(List<AdminMenuItem> items) {
    final result = <AdminMenuItem>[];
    for (final item in items) {
      if (item.isDivider) {
        result.add(item);
        continue;
      }
      if (item.isLink && !isMenuLinkAllowed(item.apiPath!)) continue;

      final filteredChildren = filterMenu(item.children);
      if (item.children.isNotEmpty &&
          filteredChildren.isEmpty &&
          !item.isLink) {
        continue;
      }
      result.add(item.copyWith(children: filteredChildren));
    }
    return result;
  }

  List<AdminMenuItem> visibleMenuLinks() {
    final links = <AdminMenuItem>[];
    void collect(List<AdminMenuItem> items) {
      for (final item in items) {
        if (item.isLink &&
            (item.label == null || item.label!.trim().isNotEmpty)) {
          links.add(item);
        }
        if (item.children.isNotEmpty) collect(item.children);
      }
    }

    collect(filterMenu(session.menu));
    return links;
  }

  bool _canAccessArea({
    required List<String> modules,
    required List<String> menuFragments,
    List<String> features = const [],
    bool finance = false,
  }) {
    if (finance && !canSeeFinance) return false;
    if (!_hasPermission(modules, AdminAction.view)) return false;
    if (features.isNotEmpty && !_hasFeature(features)) return false;
    if (!_hasMenuMatching(menuFragments)) return false;
    return true;
  }

  bool _hasPermission(List<String> modules, AdminAction action) {
    final access = session.access;
    if (access == null) return true;
    final permissions = AdminPermissions(access.permissions);
    if (permissions.modules.isEmpty) return false;
    return permissions.matchesModule(modules, action);
  }

  bool _hasFeature(List<String> candidates) {
    if (session.features.isEmpty) return false;
    return features.matchesAny(candidates);
  }

  bool _hasMenuMatching(List<String> fragments) {
    final paths = _allMenuPaths(session.menu);
    if (paths.isEmpty) return true;
    final normalizedFragments = fragments
        .map((fragment) => fragment.toLowerCase())
        .toList(growable: false);

    for (final path in paths) {
      if (isRouteDenied(path)) continue;
      final lowered = path.toLowerCase();
      if (normalizedFragments.any(lowered.contains)) return true;
    }
    return false;
  }

  _MenuRule? _ruleForPath(String path) {
    final lowered = path.toLowerCase();
    if (_matchesAny(lowered, const ['/student-attendance'])) {
      return const _MenuRule(
        modules: [
          'student_attendance',
          'studentattendance',
          'attendance',
          'student attendance',
        ],
        features: ['student_attendance', 'Student attendance'],
      );
    }
    if (_matchesAny(lowered, const ['/teacher-attendance'])) {
      return const _MenuRule(
        modules: [
          'teacher_attendance',
          'teacherattendance',
          'attendance',
          'teacher attendance',
        ],
        features: ['teacher_attendance', 'Teacher attendance'],
      );
    }
    if (_matchesAny(lowered, const [
      '/monthly-fee',
      '/fee',
      '/feecollection',
      '/fee-collection',
    ])) {
      return const _MenuRule(
        modules: [
          'fee_collection',
          'feecollection',
          'fees',
          'fee',
          'monthly_fees',
          'monthlyfees',
          'fee collection',
        ],
        features: ['fee_collection', 'Fee collection', 'fees'],
        finance: true,
      );
    }
    if (_matchesAny(lowered, const [
      '/finances',
      '/finance',
      '/expenses',
      '/expense',
      '/income',
      '/accounting',
    ])) {
      return const _MenuRule(
        modules: [
          'expenses_finance',
          'expensesfinance',
          'expenses',
          'finances',
          'finance',
          'income_expense',
          'accounting',
          'expenses & finance',
        ],
        features: [
          'expenses_finance',
          'Expenses & finance',
          'expenses',
          'finance',
        ],
        finance: true,
      );
    }
    if (_matchesAny(lowered, const ['/classes', '/class'])) {
      return const _MenuRule(
        modules: [
          'classes',
          'class',
          'classes_subjects',
          'classes & subjects',
          'classessubjects',
          'classes_batches',
          'classes & batches',
        ],
      );
    }
    if (_matchesAny(lowered, const ['/results', '/result'])) {
      return const _MenuRule(
        modules: [
          'results',
          'result',
          'exams_grading',
          'exams & grading',
          'examsgrading',
        ],
        features: ['results', 'exams_grading', 'Exams & grading'],
      );
    }
    if (_matchesAny(lowered, const ['/exams', '/exam'])) {
      return const _MenuRule(
        modules: [
          'exams',
          'exam',
          'exams_grading',
          'exams & grading',
          'examsgrading',
        ],
        features: ['exams_grading', 'Exams & grading', 'exams', 'results'],
      );
    }
    if (_matchesAny(lowered, const ['/routines', '/routine'])) {
      return const _MenuRule(
        modules: [
          'class_routine',
          'class routine',
          'classroutines',
          'routine',
          'routines',
          'class_diary',
          'class diary',
          'classdiary',
          'diary',
          'diaries',
          'exam_routines',
          'exam routine',
          'examroutines',
        ],
        features: [
          'class_routine',
          'Class routine',
          'class_diary',
          'Class diary',
          'exams_grading',
          'Exams & grading',
        ],
      );
    }
    if (_matchesAny(lowered, const ['/diaries', '/diary'])) {
      return const _MenuRule(
        modules: [
          'class_diary',
          'class diary',
          'classdiary',
          'diary',
          'diaries',
        ],
        features: ['class_diary', 'Class diary'],
      );
    }
    if (_matchesAny(lowered, const ['/questions', '/question'])) {
      return const _MenuRule(
        modules: [
          'question_bank',
          'question bank',
          'questionbank',
          'questions',
          'question',
        ],
        features: ['question_bank', 'Question bank'],
      );
    }
    if (_matchesAny(lowered, const ['/smart-attendance'])) {
      return const _MenuRule(
        modules: ['smart_attendance', 'smart attendance', 'smartattendance'],
        features: ['smart_attendance', 'Smart attendance'],
      );
    }
    if (_matchesAny(lowered, const ['/leaves', '/leave'])) {
      return const _MenuRule(
        modules: [
          'leave_management',
          'leavemanagement',
          'leaves',
          'leave',
          'leave management',
        ],
        features: ['leave_management', 'Leave management'],
      );
    }
    if (_matchesAny(lowered, const ['/student-progress'])) {
      return const _MenuRule(
        modules: [
          'student_progress',
          'studentprogress',
          'student progress',
          'progress',
        ],
        features: ['student_progress', 'Student progress'],
      );
    }
    if (_matchesAny(lowered, const ['/students', '/admissions'])) {
      return const _MenuRule(
        modules: [
          'students',
          'students_admissions',
          'students & admissions',
          'admissions',
        ],
      );
    }
    if (_matchesAny(lowered, const ['/teachers'])) {
      return const _MenuRule(modules: ['teachers', 'teacher']);
    }
    if (_matchesAny(lowered, const ['/employees'])) {
      return const _MenuRule(
        modules: ['employees', 'employee'],
        features: ['employees', 'Employees'],
      );
    }
    if (_matchesAny(lowered, const ['/parents'])) {
      return const _MenuRule(
        modules: [
          'parents',
          'parent',
          'parent_management',
          'parentmanagement',
          'parent management',
        ],
        features: [
          'parents',
          'parent',
          'parent_management',
          'Parent management',
        ],
      );
    }
    if (_matchesAny(lowered, const ['/notifications', '/notice', '/sms'])) {
      return const _MenuRule(
        modules: [
          'sms_notifications',
          'smsnotifications',
          'notifications',
          'notification',
          'notices',
          'sms',
          'sms & notifications',
        ],
        features: ['sms_notifications', 'SMS & notifications', 'notifications'],
      );
    }
    if (_matchesAny(lowered, const ['/transfer-certificates', '/admissions'])) {
      if (lowered.contains('/transfer-certificate')) {
        return const _MenuRule(
          modules: [
            'transfer_certificate',
            'transfercertificates',
            'transfer_certificates',
            'transfercertificate',
            'transfer certificate',
            'tc',
          ],
          features: ['transfer_certificate', 'Transfer certificate'],
        );
      }
      return const _MenuRule(
        modules: [
          'students',
          'students_admissions',
          'students & admissions',
          'admissions',
        ],
      );
    }

    final segments = path
        .split('/')
        .where((segment) => segment.isNotEmpty)
        .toList(growable: false);
    if (segments.isEmpty) return null;
    final first = segments.first == 'admin' && segments.length > 1
        ? segments[1]
        : segments.first;
    if (const {
      'dashboard',
      'profile',
      'me',
      'settings',
      'account',
    }.contains(first)) {
      return null;
    }
    if (int.tryParse(first) != null) return null;
    final normalized = _normalizeKey(first);
    final candidates = <String>{
      first,
      normalized,
      normalized.endsWith('s')
          ? normalized.substring(0, normalized.length - 1)
          : '${normalized}s',
    };
    return _MenuRule(modules: candidates.toList(growable: false));
  }

  static bool _matchesAny(String path, List<String> fragments) {
    return fragments.any(path.contains);
  }

  static List<String> _allMenuPaths(List<AdminMenuItem> items) {
    final paths = <String>[];
    for (final item in items) {
      if (item.isLink) {
        final normalized = normalizeAdminPath(item.apiPath!);
        if (normalized.isNotEmpty) paths.add(normalized);
      }
      if (item.children.isNotEmpty) {
        paths.addAll(_allMenuPaths(item.children));
      }
    }
    return paths;
  }
}

class _MenuRule {
  final List<String> modules;
  final List<String> features;
  final bool finance;

  const _MenuRule({
    required this.modules,
    this.features = const [],
    this.finance = false,
  });
}

String normalizeAdminPath(String rawPath) {
  var path = rawPath.trim();
  if (path.isEmpty) return '';

  final uri = Uri.tryParse(path);
  if (uri != null && (uri.hasScheme || uri.host.isNotEmpty)) {
    path = uri.path;
  }

  final queryIndex = path.indexOf('?');
  if (queryIndex >= 0) path = path.substring(0, queryIndex);
  final fragmentIndex = path.indexOf('#');
  if (fragmentIndex >= 0) path = path.substring(0, fragmentIndex);

  path = path.trim();
  if (path.isEmpty) return '';
  if (!path.startsWith('/')) path = '/$path';
  path = path.replaceAll(RegExp(r'/+'), '/');

  if (path == '/api/v1' || path.startsWith('/api/v1/')) {
    path = path.substring(7);
    if (path.isEmpty) path = '/';
  }

  if (path.length > 1 && path.endsWith('/')) {
    path = path.substring(0, path.length - 1);
  }
  if (path.endsWith('/*')) {
    path = path.substring(0, path.length - 2);
  }
  return path;
}

String _normalizeKey(String value) {
  return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
}
