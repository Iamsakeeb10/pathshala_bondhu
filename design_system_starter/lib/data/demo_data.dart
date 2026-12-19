import 'package:flutter/material.dart';

import '../core/constants/app_assets.dart';
import '../core/theme/app_colors.dart';

/// Demo summary used by the dashboard donut + legend.
class DemoAttendanceSummary {
  const DemoAttendanceSummary._();

  static const String total = '20';
  static const int present = 12;
  static const int lateEntry = 3;
  static const int absent = 2;
  static const int onLeave = 1;
  static const int earlyExit = 1;
  static const int dayOff = 1;
}

/// One row in the dashboard "Attendance Feed".
class DemoFeedItem {
  const DemoFeedItem({
    required this.name,
    required this.time,
    required this.relative,
    required this.method,
    this.location,
    this.badge,
    this.late = false,
  });

  final String name;
  final String time;
  final String relative;
  final String method;
  final String? location;
  final String? badge;
  final bool late;
}

const demoFeedItems = <DemoFeedItem>[
  DemoFeedItem(
    name: 'Ayesha Rahman',
    time: '09:02 AM',
    relative: '2 min ago',
    method: AppAssets.faceRecognition,
    location: 'Dhaka HQ',
    badge: 'Late',
    late: true,
  ),
  DemoFeedItem(
    name: 'Tanvir Hossain',
    time: '08:57 AM',
    relative: '7 min ago',
    method: AppAssets.fingerprint,
    location: 'Dhaka HQ',
  ),
  DemoFeedItem(
    name: 'Nusrat Jahan',
    time: '08:51 AM',
    relative: '13 min ago',
    method: AppAssets.rfId,
    location: 'Gulshan Branch',
  ),
  DemoFeedItem(
    name: 'Rafiul Karim',
    time: '08:45 AM',
    relative: '19 min ago',
    method: AppAssets.faceRecognition,
    location: 'Remote',
  ),
];

/// One row in the attendance report list.
class DemoReportRow {
  const DemoReportRow({
    required this.name,
    required this.entry,
    required this.exit,
    required this.hours,
    this.status,
    this.statusColor,
  });

  final String name;
  final String entry;
  final String exit;
  final String hours;
  final String? status;
  final Color? statusColor;
}

const demoReportRows = <DemoReportRow>[
  DemoReportRow(
    name: 'Ayesha Rahman',
    entry: '09:02 AM',
    exit: '06:11 PM',
    hours: '9h 9m',
    status: 'Late',
    statusColor: AppColors.statusLateEntry,
  ),
  DemoReportRow(
    name: 'Tanvir Hossain',
    entry: '08:57 AM',
    exit: '06:03 PM',
    hours: '9h 6m',
  ),
  DemoReportRow(
    name: 'Nusrat Jahan',
    entry: '08:51 AM',
    exit: '05:40 PM',
    hours: '8h 49m',
    status: 'Early Exit',
    statusColor: AppColors.statusEarlyExit,
  ),
  DemoReportRow(
    name: 'Rafiul Karim',
    entry: '—',
    exit: '—',
    hours: '0h',
    status: 'Absent',
    statusColor: AppColors.statusAbsent,
  ),
  DemoReportRow(
    name: 'Sadia Islam',
    entry: '—',
    exit: '—',
    hours: '0h',
    status: 'On Leave',
    statusColor: AppColors.statusOnLeave,
  ),
  DemoReportRow(
    name: 'Imran Chowdhury',
    entry: '—',
    exit: '—',
    hours: '0h',
    status: 'Day Off',
    statusColor: AppColors.statusOffDay,
  ),
];
