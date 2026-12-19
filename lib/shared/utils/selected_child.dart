import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/students/provider/student_provider.dart';

/// Selected child name for [CustomAppBar] subtitles.
String? selectedChildName(BuildContext context) {
  final name = context.watch<StudentProvider>().selectedStudent?.user?.name;
  if (name == null || name.trim().isEmpty) return null;
  return name.trim();
}
