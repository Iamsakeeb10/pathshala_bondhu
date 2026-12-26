import 'package:flutter/material.dart';

import '../models/admin_session.dart';
import 'admin_access_policy.dart';
import 'admin_module_access.dart';
import 'admin_navigation.dart';
import 'admin_v1_access.dart';

/// Top-level drawer groups, in the order they appear.
enum AdminDrawerGroup { daily, people, fees, academics, communication }

/// One row in the admin drawer. A row with children expands and collapses.
class AdminDrawerNode {
  final String id;
  final String? label;
  final String? labelKey;
  final IconData icon;
  final AdminHomeDestination? destination;
  final List<AdminDrawerNode> children;
  final AdminDrawerGroup? group;

  const AdminDrawerNode({
    required this.id,
    required this.icon,
    this.label,
    this.labelKey,
    this.destination,
    this.children = const [],
    this.group,
  });

  bool get isExpandable => children.isNotEmpty;

  AdminDrawerNode copyWith({
    String? id,
    List<AdminDrawerNode>? children,
    AdminDrawerGroup? group,
  }) {
    return AdminDrawerNode(
      id: id ?? this.id,
      label: label,
      labelKey: labelKey,
      icon: icon,
      destination: destination,
      children: children ?? this.children,
      group: group ?? this.group,
    );
  }

  bool containsDestination(AdminHomeDestination? target) {
    if (target == null) return false;
    if (destination == target) return true;
    return children.any((child) => child.containsDestination(target));
  }
}

class _MenuCandidate {
  final AdminMenuItem item;
  final AdminHomeDestination? destination;
  final List<_MenuCandidate> children;
  final int order;

  const _MenuCandidate({
    required this.item,
    required this.destination,
    required this.children,
    required this.order,
  });
}

/// Destination order inside each drawer group.
const Map<AdminHomeDestination, int> _destinationOrder = {
  AdminHomeDestination.attendance: 0,
  AdminHomeDestination.studentAttendance: 1,
  AdminHomeDestination.teacherAttendance: 2,
  AdminHomeDestination.qr: 3,
  AdminHomeDestination.leaves: 4,
  AdminHomeDestination.students: 10,
  AdminHomeDestination.admissions: 11,
  AdminHomeDestination.admissionForm: 12,
  AdminHomeDestination.parents: 13,
  AdminHomeDestination.teachers: 14,
  AdminHomeDestination.employees: 15,
  AdminHomeDestination.collectFee: 20,
  AdminHomeDestination.monthlyFees: 21,
  AdminHomeDestination.dues: 22,
  AdminHomeDestination.otherFees: 23,
  AdminHomeDestination.reports: 24,
  AdminHomeDestination.feeTypes: 25,
  AdminHomeDestination.classFees: 26,
  AdminHomeDestination.incomeExpenses: 27,
  AdminHomeDestination.exams: 30,
  AdminHomeDestination.routines: 31,
  AdminHomeDestination.examRoutine: 32,
  AdminHomeDestination.diary: 33,
  AdminHomeDestination.classes: 34,
  AdminHomeDestination.sessions: 35,
  AdminHomeDestination.subjects: 36,
  AdminHomeDestination.questions: 37,
  AdminHomeDestination.studentProgress: 38,
  AdminHomeDestination.sendNotice: 40,
  AdminHomeDestination.sentHistory: 41,
  AdminHomeDestination.inbox: 42,
};

const Map<AdminHomeDestination, String> _destinationLabelKeys = {
  AdminHomeDestination.students: 'students',
  AdminHomeDestination.admissions: 'admin_admissions',
  AdminHomeDestination.admissionForm: 'admin_admit_student',
  AdminHomeDestination.parents: 'parents',
  AdminHomeDestination.monthlyFees: 'admin_monthly_fees',
  AdminHomeDestination.dues: 'admin_dues',
  AdminHomeDestination.otherFees: 'admin_other_fees',
  AdminHomeDestination.feeTypes: 'admin_fee_types',
  AdminHomeDestination.classFees: 'admin_class_fees',
  AdminHomeDestination.reports: 'admin_reports',
  AdminHomeDestination.collectFee: 'admin_collect_fee',
  AdminHomeDestination.studentAttendance: 'admin_student_attendance',
  AdminHomeDestination.teacherAttendance: 'admin_teacher_attendance',
  AdminHomeDestination.attendance: 'attendance',
  AdminHomeDestination.leaves: 'admin_leave_requests',
  AdminHomeDestination.sendNotice: 'admin_send_notice',
  AdminHomeDestination.sentHistory: 'admin_sent_history',
  AdminHomeDestination.inbox: 'admin_inbox',
  AdminHomeDestination.classes: 'admin_drawer_classes',
  AdminHomeDestination.sessions: 'admin_sessions',
  AdminHomeDestination.subjects: 'admin_subjects_list',
  AdminHomeDestination.teachers: 'admin_teachers',
  AdminHomeDestination.employees: 'admin_employees',
  AdminHomeDestination.exams: 'admin_drawer_exams',
  AdminHomeDestination.qr: 'admin_scan_qr',
  AdminHomeDestination.incomeExpenses: 'admin_income_expenses',
  AdminHomeDestination.routines: 'admin_class_routine',
  AdminHomeDestination.diary: 'admin_class_diary',
  AdminHomeDestination.examRoutine: 'admin_exam_routine',
  AdminHomeDestination.questions: 'admin_drawer_questions',
  AdminHomeDestination.studentProgress: 'admin_student_progress',
};

AdminDrawerGroup? adminDrawerGroupFor(AdminHomeDestination destination) {
  switch (destination) {
    case AdminHomeDestination.attendance:
    case AdminHomeDestination.studentAttendance:
    case AdminHomeDestination.teacherAttendance:
    case AdminHomeDestination.qr:
    case AdminHomeDestination.leaves:
      return AdminDrawerGroup.daily;
    case AdminHomeDestination.students:
    case AdminHomeDestination.admissions:
    case AdminHomeDestination.admissionForm:
    case AdminHomeDestination.parents:
    case AdminHomeDestination.teachers:
    case AdminHomeDestination.employees:
      return AdminDrawerGroup.people;
    case AdminHomeDestination.collectFee:
    case AdminHomeDestination.monthlyFees:
    case AdminHomeDestination.dues:
    case AdminHomeDestination.otherFees:
    case AdminHomeDestination.reports:
    case AdminHomeDestination.feeTypes:
    case AdminHomeDestination.classFees:
    case AdminHomeDestination.incomeExpenses:
      return AdminDrawerGroup.fees;
    case AdminHomeDestination.exams:
    case AdminHomeDestination.routines:
    case AdminHomeDestination.examRoutine:
    case AdminHomeDestination.diary:
    case AdminHomeDestination.classes:
    case AdminHomeDestination.sessions:
    case AdminHomeDestination.subjects:
    case AdminHomeDestination.questions:
    case AdminHomeDestination.studentProgress:
      return AdminDrawerGroup.academics;
    case AdminHomeDestination.sendNotice:
    case AdminHomeDestination.sentHistory:
    case AdminHomeDestination.inbox:
      return AdminDrawerGroup.communication;
    case AdminHomeDestination.profile:
      return null;
  }
}

IconData adminDrawerIconFor(AdminHomeDestination? destination, String label) {
  switch (destination) {
    case AdminHomeDestination.students:
      return Icons.badge_outlined;
    case AdminHomeDestination.admissions:
      return Icons.how_to_reg_outlined;
    case AdminHomeDestination.admissionForm:
      return Icons.person_add_alt_1_outlined;
    case AdminHomeDestination.parents:
      return Icons.family_restroom_outlined;
    case AdminHomeDestination.teachers:
      return Icons.school_outlined;
    case AdminHomeDestination.employees:
      return Icons.work_outline;
    case AdminHomeDestination.studentAttendance:
      return Icons.fact_check_outlined;
    case AdminHomeDestination.teacherAttendance:
      return Icons.co_present_outlined;
    case AdminHomeDestination.attendance:
      return Icons.checklist_outlined;
    case AdminHomeDestination.qr:
      return Icons.qr_code_scanner_rounded;
    case AdminHomeDestination.leaves:
      return Icons.event_busy_outlined;
    case AdminHomeDestination.monthlyFees:
      return Icons.calendar_month_outlined;
    case AdminHomeDestination.collectFee:
      return Icons.point_of_sale_outlined;
    case AdminHomeDestination.otherFees:
      return Icons.price_change_outlined;
    case AdminHomeDestination.feeTypes:
      return Icons.category_outlined;
    case AdminHomeDestination.classFees:
      return Icons.table_chart_outlined;
    case AdminHomeDestination.dues:
      return Icons.receipt_long_outlined;
    case AdminHomeDestination.reports:
      return Icons.bar_chart_outlined;
    case AdminHomeDestination.incomeExpenses:
      return Icons.account_balance_outlined;
    case AdminHomeDestination.exams:
      return Icons.assignment_outlined;
    case AdminHomeDestination.routines:
      return Icons.calendar_view_week_outlined;
    case AdminHomeDestination.examRoutine:
      return Icons.event_note_outlined;
    case AdminHomeDestination.diary:
      return Icons.menu_book_outlined;
    case AdminHomeDestination.classes:
      return Icons.class_outlined;
    case AdminHomeDestination.sessions:
      return Icons.event_available_outlined;
    case AdminHomeDestination.subjects:
      return Icons.menu_book_outlined;
    case AdminHomeDestination.questions:
      return Icons.quiz_outlined;
    case AdminHomeDestination.studentProgress:
      return Icons.insights_outlined;
    case AdminHomeDestination.sendNotice:
      return Icons.campaign_outlined;
    case AdminHomeDestination.sentHistory:
      return Icons.history_outlined;
    case AdminHomeDestination.inbox:
      return Icons.inbox_outlined;
    case AdminHomeDestination.profile:
      return Icons.person_outline;
    case null:
      break;
  }
  final key = label.toLowerCase();
  if (key.contains('import')) return Icons.upload_file_outlined;
  if (key.contains('new admission')) return Icons.note_add_outlined;
  if (key.contains('add student') || key.contains('create student')) {
    return Icons.person_add_outlined;
  }
  if (key.contains('admission')) return Icons.how_to_reg_outlined;
  if (key.contains('student attendance')) return Icons.fact_check_outlined;
  if (key.contains('teacher attendance')) return Icons.co_present_outlined;
  if (key.contains('attendance')) return Icons.checklist_outlined;
  if (key.contains('teacher')) return Icons.school_outlined;
  if (key.contains('employee')) return Icons.work_outline;
  if (key.contains('parent')) return Icons.family_restroom_outlined;
  if (key.contains('student')) return Icons.badge_outlined;
  if (key.contains('fee type')) return Icons.category_outlined;
  if (key.contains('collect')) return Icons.point_of_sale_outlined;
  if (key.contains('due') || key.contains('unpaid')) {
    return Icons.receipt_long_outlined;
  }
  if (key.contains('fee')) return Icons.payments_outlined;
  if (key.contains('exam routine')) return Icons.event_note_outlined;
  if (key.contains('routine')) return Icons.calendar_view_week_outlined;
  if (key.contains('diary')) return Icons.menu_book_outlined;
  if (key.contains('exam')) return Icons.assignment_outlined;
  if (key.contains('question')) return Icons.quiz_outlined;
  if (key.contains('class')) return Icons.class_outlined;
  if (key.contains('leave')) return Icons.event_busy_outlined;
  if (key.contains('history')) return Icons.history_outlined;
  if (key.contains('inbox')) return Icons.inbox_outlined;
  if (key.contains('notice') || key.contains('notification')) {
    return Icons.campaign_outlined;
  }
  return Icons.folder_outlined;
}

bool _canOpenFees(AdminAccessPolicy policy) {
  if (!canManageFees(policy, AdminAction.view)) return false;
  if (policy.isRouteDenied('/admin/monthly-fees') &&
      policy.isRouteDenied('/admin/monthly-fees/unpaid')) {
    return false;
  }
  final features = policy.session.features
      .map(
        (feature) => feature.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), ''),
      )
      .toSet();
  return const {'feecollection', 'fees'}.any(features.contains);
}

/// Whether this user may open [destination].
bool adminDrawerDestinationAllowed(
  AdminHomeDestination destination,
  AdminAccessPolicy policy,
) {
  switch (destination) {
    case AdminHomeDestination.students:
    case AdminHomeDestination.admissions:
    case AdminHomeDestination.admissionForm:
      return policy.canViewStudents;
    case AdminHomeDestination.parents:
      return policy.canViewParents;
    case AdminHomeDestination.monthlyFees:
    case AdminHomeDestination.dues:
    case AdminHomeDestination.feeTypes:
    case AdminHomeDestination.classFees:
    case AdminHomeDestination.reports:
    case AdminHomeDestination.collectFee:
      return _canOpenFees(policy);
    case AdminHomeDestination.otherFees:
      return policy.canViewIncomeExpense || policy.canViewFees;
    case AdminHomeDestination.profile:
      return true;
    case AdminHomeDestination.studentAttendance:
      return policy.canViewStudentAttendance;
    case AdminHomeDestination.teacherAttendance:
      return policy.canViewTeacherAttendance;
    case AdminHomeDestination.attendance:
      return policy.canViewStudentAttendance || policy.canViewTeacherAttendance;
    case AdminHomeDestination.leaves:
      return policy.canViewLeaves;
    case AdminHomeDestination.sendNotice:
      return canViewNotifications(policy);
    case AdminHomeDestination.sentHistory:
      return canViewNotificationHistory(policy) || canViewNotifications(policy);
    case AdminHomeDestination.inbox:
      return canOpenAdminInbox(policy);
    case AdminHomeDestination.classes:
      return canViewAdminClasses(policy, AdminAction.view);
    case AdminHomeDestination.sessions:
      return canViewAdminSessions(policy, AdminAction.view);
    case AdminHomeDestination.subjects:
      return canViewAdminClasses(policy, AdminAction.view);
    case AdminHomeDestination.teachers:
      return canViewAdminTeachers(policy, AdminAction.view);
    case AdminHomeDestination.employees:
      return canViewAdminEmployees(policy, AdminAction.view);
    case AdminHomeDestination.exams:
      return canViewAdminExams(policy, AdminAction.view);
    case AdminHomeDestination.qr:
      return canViewAdminQr(policy, AdminAction.view);
    case AdminHomeDestination.incomeExpenses:
      return canViewAdminExpenses(policy, AdminAction.view);
    case AdminHomeDestination.routines:
      return canViewAdminClassRoutines(policy, AdminAction.view) ||
          canViewAdminRoutines(policy, AdminAction.view);
    case AdminHomeDestination.diary:
      return canViewAdminDiary(policy, AdminAction.view) ||
          canViewAdminRoutines(policy, AdminAction.view);
    case AdminHomeDestination.examRoutine:
      return canViewAdminExamRoutines(policy, AdminAction.view) ||
          canViewAdminRoutines(policy, AdminAction.view);
    case AdminHomeDestination.questions:
      return canViewAdminQuestions(policy, AdminAction.view);
    case AdminHomeDestination.studentProgress:
      return canViewStudentProgress(policy);
  }
}

bool _isExcludedModulePath(String path) {
  if (path.contains('/online-exam')) return true;
  if (path.contains('/question-paper')) return true;
  if (path.contains('/transfer-certificate')) return true;
  if (path.contains('/staff-role') || path.contains('/staff-access')) {
    return true;
  }
  if (path.contains('/book-list') || path.contains('/promotion')) return true;
  if (path.contains('/leaves/types') ||
      path.contains('/leaves/balances') ||
      path.contains('/leave-type')) {
    return true;
  }
  if (path.contains('/expense-type')) return true;
  if (path.contains('/semester') ||
      path.contains('/annual-result') ||
      path.contains('/marksheet') ||
      path.contains('/admit-card')) {
    return true;
  }
  if (path.contains('/school/profile')) return true;
  if (path.contains('/school-media') ||
      path.contains('/invoice-customizer') ||
      path.contains('/grade-system') ||
      path.contains('/grades') ||
      path.contains('/routines/settings') ||
      path.contains('/staff-account')) {
    return true;
  }
  if ((path.contains('/questions/') &&
          (path.endsWith('/create') || path.contains('/edit'))) ||
      ((path.contains('/academic-session') ||
              path.contains('/subject') ||
              path.contains('/grade-system')) &&
          (path.endsWith('/create') || path.contains('/edit'))) ||
      (path.contains('/classes/') && path.contains('/edit')) ||
      (path.contains('/students/') && path.contains('/edit')) ||
      (path.contains('/admissions/') && path.contains('/edit'))) {
    return true;
  }
  if (path.contains('/diar') &&
      (path.endsWith('/create') || path.contains('/edit'))) {
    return true;
  }
  if ((path.contains('/fee-type') ||
          path.contains('/monthly-fee-amount') ||
          path.contains('/teachers') ||
          path.contains('/employees')) &&
      (path.endsWith('/create') ||
          path.contains('/edit') ||
          path.contains('/delete'))) {
    return true;
  }
  return false;
}

bool _isDashboardPath(String path) {
  return path == '/admin/dashboard' || path.endsWith('/dashboard');
}

bool _isVisibleLink(AdminMenuItem item, String path, AdminAccessPolicy policy) {
  final normalized = path.toLowerCase();
  if (normalized.isEmpty || _isExcludedModulePath(normalized)) return false;
  if (_isDashboardPath(normalized)) return false;
  final feeLink =
      normalized.contains('/monthly-fees') ||
      normalized.contains('/fee-collection') ||
      normalized.contains('/fee-types') ||
      normalized.contains('/monthly-fee-amounts');
  if (policy.isRouteDenied(normalized) ||
      (!policy.isMenuLinkAllowed(normalized) &&
          !(feeLink && _canOpenFees(policy)))) {
    return false;
  }
  final destination = adminDestinationForPath(normalized);
  if (destination == null || destination == AdminHomeDestination.profile) {
    return false;
  }
  return adminDrawerDestinationAllowed(destination, policy);
}

/// Builds the ordered drawer groups for [session].
List<AdminDrawerNode> buildAdminDrawerMenu(AdminSession session) {
  final policy = AdminAccessPolicy(session);
  var order = 0;
  final seen = <AdminHomeDestination>{};

  List<_MenuCandidate> collect(List<AdminMenuItem> items) {
    final result = <_MenuCandidate>[];
    for (final item in items) {
      if (item.isDivider) continue;
      final children = collect(item.children);
      AdminHomeDestination? destination;
      var visible = false;
      if (item.isLink &&
          (item.label == null || item.label!.trim().isNotEmpty)) {
        final path = normalizeAdminPath(item.apiPath ?? '');
        if (_isVisibleLink(item, path, policy)) {
          destination = adminDestinationForPath(path.toLowerCase());
          visible = destination != null;
        }
      }
      var duplicate = false;
      if (visible && destination != null) {
        if (seen.contains(destination)) {
          visible = false;
          destination = null;
          duplicate = true;
        } else {
          seen.add(destination);
        }
      }
      if (!visible && children.isEmpty) continue;
      if (duplicate && children.isNotEmpty) {
        result.addAll(children);
        continue;
      }
      final label = item.label?.trim() ?? '';
      if (!visible && label.isEmpty && children.length == 1) {
        result.add(children.single);
        continue;
      }
      result.add(
        _MenuCandidate(
          item: item,
          destination: visible ? destination : null,
          children: children,
          order: order++,
        ),
      );
    }
    return result;
  }

  final roots = collect(session.menu);

  final grouped = <AdminDrawerGroup, List<AdminDrawerNode>>{
    for (final group in AdminDrawerGroup.values) group: <AdminDrawerNode>[],
  };

  AdminDrawerGroup? groupOfCandidate(_MenuCandidate candidate) {
    final destination = candidate.destination;
    if (destination != null) return adminDrawerGroupFor(destination);
    final counts = <AdminDrawerGroup, int>{};
    void count(_MenuCandidate node) {
      final dest = node.destination;
      if (dest != null) {
        final group = adminDrawerGroupFor(dest);
        if (group != null) counts[group] = (counts[group] ?? 0) + 1;
      }
      for (final child in node.children) {
        count(child);
      }
    }

    count(candidate);
    if (counts.isEmpty) return null;
    AdminDrawerGroup? best;
    var bestCount = -1;
    for (final group in AdminDrawerGroup.values) {
      final value = counts[group] ?? 0;
      if (value > bestCount) {
        best = group;
        bestCount = value;
      }
    }
    return best;
  }

  AdminDrawerNode toNode(_MenuCandidate candidate, String id) {
    final label = candidate.item.label?.trim();
    final children = <AdminDrawerNode>[
      for (var i = 0; i < candidate.children.length; i++)
        toNode(candidate.children[i], '$id-$i'),
    ];
    return AdminDrawerNode(
      id: id,
      label: label == null || label.isEmpty ? null : label,
      labelKey: candidate.destination != null
          ? _destinationLabelKeys[candidate.destination]
          : _nestedGroupLabelKey(candidate, label),
      icon: adminDrawerIconFor(
        candidate.destination,
        '${label ?? ''} ${candidate.item.icon ?? ''}',
      ),
      destination: candidate.destination,
      children: _collapseSingleChildGroups(children),
    );
  }

  void place(_MenuCandidate candidate, String id) {
    // A server group whose children belong to different groups is split so
    // each child lands in its serial group.
    if (candidate.destination == null && candidate.children.length > 1) {
      final childGroups = candidate.children.map(groupOfCandidate).toSet();
      if (childGroups.length > 1) {
        for (var i = 0; i < candidate.children.length; i++) {
          place(candidate.children[i], '$id-$i');
        }
        return;
      }
    }
    final group = groupOfCandidate(candidate);
    if (group == null) return;
    grouped[group]!.add(toNode(candidate, id));
  }

  for (var i = 0; i < roots.length; i++) {
    place(roots[i], 'menu-$i');
  }

  // Allowed destinations missing from the menu.
  for (final destination in _destinationOrder.keys) {
    if (destination == AdminHomeDestination.attendance ||
        destination == AdminHomeDestination.admissionForm) {
      continue;
    }
    if (seen.contains(destination)) continue;
    if (destination == AdminHomeDestination.collectFee &&
        !canManageFees(policy, AdminAction.create)) {
      continue;
    }
    if (!adminDrawerDestinationAllowed(destination, policy)) continue;
    final group = adminDrawerGroupFor(destination);
    if (group == null) continue;
    seen.add(destination);
    grouped[group]!.add(
      AdminDrawerNode(
        id: 'extra-${destination.name}',
        labelKey: _destinationLabelKeys[destination],
        icon: adminDrawerIconFor(destination, ''),
        destination: destination,
      ),
    );
  }

  final result = <AdminDrawerNode>[];
  for (final group in AdminDrawerGroup.values) {
    var nodes = grouped[group]!;
    if (nodes.isEmpty) continue;
    if (group == AdminDrawerGroup.daily) {
      nodes = _nestAttendance(nodes);
    }
    nodes = _sortNodes(nodes);
    nodes = _collapseSingleChildGroups(nodes);
    if (nodes.length == 1) {
      final only = nodes.single;
      result.add(only.copyWith(group: group));
      continue;
    }
    result.add(
      AdminDrawerNode(
        id: 'group-${group.name}',
        labelKey: _groupLabelKey(group),
        icon: _groupIcon(group),
        children: nodes,
        group: group,
      ),
    );
  }
  return _withUniqueIcons(result);
}

/// Icons kept for the drawer rows that sit outside the module list.
final Set<IconData> _reservedDrawerIcons = {
  Icons.home_outlined,
  Icons.person_outline,
  Icons.logout_rounded,
};

const List<IconData> _spareDrawerIcons = [
  Icons.apps_outlined,
  Icons.widgets_outlined,
  Icons.dashboard_customize_outlined,
  Icons.view_list_outlined,
  Icons.grid_view_outlined,
  Icons.layers_outlined,
  Icons.bookmark_outline,
  Icons.label_outline,
  Icons.article_outlined,
  Icons.description_outlined,
  Icons.inventory_2_outlined,
  Icons.topic_outlined,
  Icons.source_outlined,
  Icons.library_books_outlined,
  Icons.collections_bookmark_outlined,
  Icons.rule_outlined,
  Icons.task_outlined,
  Icons.list_alt_outlined,
  Icons.summarize_outlined,
  Icons.space_dashboard_outlined,
];

/// Gives every drawer row its own icon, including nested server items.
List<AdminDrawerNode> _withUniqueIcons(List<AdminDrawerNode> nodes) {
  final used = <IconData>{..._reservedDrawerIcons};

  IconData choose(IconData preferred) {
    if (used.add(preferred)) return preferred;
    for (final spare in _spareDrawerIcons) {
      if (used.add(spare)) return spare;
    }
    return preferred;
  }

  AdminDrawerNode visit(AdminDrawerNode node) {
    return AdminDrawerNode(
      id: node.id,
      label: node.label,
      labelKey: node.labelKey,
      icon: choose(node.icon),
      destination: node.destination,
      children: [for (final child in node.children) visit(child)],
      group: node.group,
    );
  }

  return [for (final node in nodes) visit(node)];
}

/// Maps a nested website group to its own app label. Parent group keys stay
/// on the top-level row so Academics does not repeat as the nested title.
String? _nestedGroupLabelKey(_MenuCandidate candidate, String? label) {
  if (candidate.children.isEmpty) return null;
  final mapped = _serverNestedGroupLabelKey(label);
  if (mapped != null) return mapped;
  if (_repeatsParentGroupLabel(label)) {
    return _nestedKeyForGroup(_groupOfNestedCandidate(candidate));
  }
  return null;
}

AdminDrawerGroup? _groupOfNestedCandidate(_MenuCandidate candidate) {
  final counts = <AdminDrawerGroup, int>{};
  void count(_MenuCandidate node) {
    final destination = node.destination;
    if (destination != null) {
      final group = adminDrawerGroupFor(destination);
      if (group != null) counts[group] = (counts[group] ?? 0) + 1;
    }
    for (final child in node.children) {
      count(child);
    }
  }

  count(candidate);
  if (counts.isEmpty) return null;
  AdminDrawerGroup? best;
  var bestCount = -1;
  for (final group in AdminDrawerGroup.values) {
    final value = counts[group] ?? 0;
    if (value > bestCount) {
      best = group;
      bestCount = value;
    }
  }
  return best;
}

String? _nestedKeyForGroup(AdminDrawerGroup? group) {
  switch (group) {
    case AdminDrawerGroup.academics:
      return 'admin_drawer_academic_setup';
    case AdminDrawerGroup.daily:
    case AdminDrawerGroup.people:
    case AdminDrawerGroup.fees:
    case AdminDrawerGroup.communication:
    case null:
      return null;
  }
}

bool _repeatsParentGroupLabel(String? label) {
  final normalized = (label ?? '').trim().toLowerCase();
  if (normalized.isEmpty) return false;
  const aliases = {
    'academics',
    'academic',
    'একাডেমিক',
    'শিক্ষা',
    'people',
    'সদস্য',
    'fees',
    'fees and money',
    'ফি',
    'ফি ও হিসাব',
    'daily work',
    'দৈনিক কাজ',
    'communication',
    'যোগাযোগ',
  };
  return aliases.contains(normalized) || aliases.contains((label ?? '').trim());
}

String? _serverNestedGroupLabelKey(String? label) {
  final normalized = (label ?? '').trim().toLowerCase();
  if (normalized.isEmpty) return null;
  const keys = <String, String>{
    'academic setup': 'admin_drawer_academic_setup',
    'academic': 'admin_drawer_academic_setup',
    'academics': 'admin_drawer_academic_setup',
    'একাডেমিক সেটআপ': 'admin_drawer_academic_setup',
    'একাডেমিক': 'admin_drawer_academic_setup',
    'শিক্ষা সেটআপ': 'admin_drawer_academic_setup',
    'শিক্ষা': 'admin_drawer_academic_setup',
    'question bank': 'admin_question_bank',
    'প্রশ্নব্যাংক': 'admin_question_bank',
    'প্রশ্নভাণ্ডার': 'admin_question_bank',
    'student': 'students',
    'students': 'students',
    'শিক্ষার্থী': 'students',
    'leave group': 'admin_leave_requests',
    'leaves': 'admin_leave_requests',
    'ছুটি': 'admin_leave_requests',
    'ছুটির আবেদন': 'admin_leave_requests',
  };
  return keys[normalized] ?? keys[(label ?? '').trim()];
}

String _groupLabelKey(AdminDrawerGroup group) {
  switch (group) {
    case AdminDrawerGroup.daily:
      return 'admin_drawer_daily';
    case AdminDrawerGroup.people:
      return 'admin_drawer_people';
    case AdminDrawerGroup.fees:
      return 'admin_drawer_fees';
    case AdminDrawerGroup.academics:
      return 'admin_drawer_academics';
    case AdminDrawerGroup.communication:
      return 'admin_drawer_communication';
  }
}

IconData _groupIcon(AdminDrawerGroup group) {
  switch (group) {
    case AdminDrawerGroup.daily:
      return Icons.today_outlined;
    case AdminDrawerGroup.people:
      return Icons.groups_outlined;
    case AdminDrawerGroup.fees:
      return Icons.account_balance_wallet_outlined;
    case AdminDrawerGroup.academics:
      return Icons.auto_stories_outlined;
    case AdminDrawerGroup.communication:
      return Icons.forum_outlined;
  }
}

List<AdminDrawerNode> _nestAttendance(List<AdminDrawerNode> nodes) {
  final attendance = nodes
      .where(
        (node) =>
            node.children.isEmpty &&
            (node.destination == AdminHomeDestination.studentAttendance ||
                node.destination == AdminHomeDestination.teacherAttendance),
      )
      .toList();
  if (attendance.length < 2) return nodes;

  final nested = AdminDrawerNode(
    id: 'attendance-group',
    labelKey: 'attendance',
    icon: Icons.checklist_outlined,
    destination: AdminHomeDestination.attendance,
    children: _sortNodes(attendance),
  );
  final result = <AdminDrawerNode>[];
  var inserted = false;
  for (final node in nodes) {
    if (attendance.contains(node)) {
      if (!inserted) {
        result.add(nested);
        inserted = true;
      }
      continue;
    }
    result.add(node);
  }
  return result;
}

int _nodeOrder(AdminDrawerNode node) {
  final destination = node.destination;
  if (destination != null) return _destinationOrder[destination] ?? 100;
  var best = 100;
  for (final child in node.children) {
    final value = _nodeOrder(child);
    if (value < best) best = value;
  }
  return best;
}

List<AdminDrawerNode> _sortNodes(List<AdminDrawerNode> nodes) {
  final indexed = [
    for (var i = 0; i < nodes.length; i++) (index: i, node: nodes[i]),
  ];
  indexed.sort((a, b) {
    final rank = _nodeOrder(a.node).compareTo(_nodeOrder(b.node));
    return rank != 0 ? rank : a.index.compareTo(b.index);
  });
  return [
    for (final entry in indexed)
      entry.node.copyWith(children: _sortNodes(entry.node.children)),
  ];
}

/// Replaces a group that has one child and no destination with that child.
List<AdminDrawerNode> _collapseSingleChildGroups(List<AdminDrawerNode> nodes) {
  return [
    for (final node in nodes)
      if (node.destination == null &&
          node.children.length == 1 &&
          !node.id.startsWith('group-'))
        node.children.single.copyWith(
          children: _collapseSingleChildGroups(node.children.single.children),
        )
      else
        node.copyWith(children: _collapseSingleChildGroups(node.children)),
  ];
}
