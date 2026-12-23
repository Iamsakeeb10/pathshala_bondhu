import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/token_storage.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/localization/ui_message_localizer.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_collapsible_search.dart';
import '../../../../shared/widgets/app_filter_button.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../shared/utils/image_url_helper.dart';
import '../../../core/constants/app_features.dart';
import '../../chat/screens/chat_screen.dart';
import '../data/models/teacher_model.dart';
import '../provider/teachers_provider.dart';

/// Screen displaying the school teachers directory.
///
/// Shared between Parent and Teacher roles. Layout follows the CampusLeaf
/// teachers mockup: contextual header, search, department chips, and grouped
/// rows. Page canvas stays the existing scaffold background.
class TeachersScreen extends StatefulWidget {
  const TeachersScreen({super.key});

  @override
  State<TeachersScreen> createState() => _TeachersScreenState();
}

class _TeachersScreenState extends State<TeachersScreen> {
  static const String _allDepartments = 'all';

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _showSearch = false;
  String _searchQuery = '';
  String _selectedDepartment = _allDepartments;
  int? _currentUserId;
  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserId();
    // Fetch teachers on first load
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<TeachersProvider>();
      try {
        if (provider.teachers.isEmpty && !provider.isLoading) {
          await provider.fetchTeachers(refresh: true);
        }
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    final next = !_showSearch;
    setState(() => _showSearch = next);
    if (!next) {
      _searchController.clear();
      _searchQuery = '';
      _searchFocus.unfocus();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  Future<void> _showDepartmentFilters(
    List<String> departments,
    int allCount,
  ) async {
    var draft = _selectedDepartment;
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext)!;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.translate('admin_filters'),
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        AppFilterChip(
                          label: '${l10n.translate('all_status')} ($allCount)',
                          selected: draft == _allDepartments,
                          onTap: () =>
                              setSheetState(() => draft = _allDepartments),
                        ),
                        for (final department in departments)
                          AppFilterChip(
                            label: department,
                            selected: draft == department,
                            onTap: () =>
                                setSheetState(() => draft = department),
                          ),
                      ],
                    ),
                    SizedBox(height: 22.h),
                    CustomButton(
                      text: l10n.translate('admin_clear_filters'),
                      isOutlined: true,
                      height: 48.h,
                      onPressed: () =>
                          setSheetState(() => draft = _allDepartments),
                    ),
                    SizedBox(height: 10.h),
                    CustomButton(
                      text: l10n.translate('admin_apply_filters'),
                      height: 48.h,
                      onPressed: () => Navigator.of(sheetContext).pop(draft),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (result == null || !mounted) return;
    setState(() => _selectedDepartment = result);
  }

  /// Resolve the signed-in user so their own row can be omitted.
  Future<void> _loadCurrentUserId() async {
    final rawId = await TokenStorage.getUserId();
    if (!mounted) return;
    setState(() {
      _currentUserId = rawId != null ? int.tryParse(rawId) : null;
    });
  }

  /// Teachers excluding the signed-in user, if known.
  List<TeacherListModel> _withoutCurrentUser(List<TeacherListModel> teachers) {
    if (_currentUserId == null) return teachers;
    return teachers.where((teacher) => teacher.id != _currentUserId).toList();
  }

  String _departmentOf(TeacherListModel teacher) {
    return teacher.teacher?.department?.trim() ?? '';
  }

  /// Match teachers by name, department, or specialization.
  List<TeacherListModel> _searchTeachers(List<TeacherListModel> teachers) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return teachers;

    return teachers.where((teacher) {
      final department = _departmentOf(teacher).toLowerCase();
      final specialization =
          teacher.teacher?.specialization?.toLowerCase() ?? '';
      return teacher.name.toLowerCase().contains(query) ||
          department.contains(query) ||
          specialization.contains(query);
    }).toList();
  }

  /// Apply search, then the selected department chip.
  List<TeacherListModel> _filterTeachers(List<TeacherListModel> teachers) {
    return _searchTeachers(teachers).where((teacher) {
      if (_selectedDepartment == _allDepartments) return true;
      return _departmentOf(teacher) == _selectedDepartment;
    }).toList();
  }

  /// Unique department names in first-seen order.
  List<String> _departmentsOf(List<TeacherListModel> teachers) {
    final departments = <String>[];
    for (final teacher in teachers) {
      final department = _departmentOf(teacher);
      if (department.isNotEmpty && !departments.contains(department)) {
        departments.add(department);
      }
    }
    return departments;
  }

  /// Group teachers by department, keeping unassigned rows last.
  List<_TeacherDepartmentGroup> _groupTeachers(
    List<TeacherListModel> teachers,
    AppLocalizations localizations,
  ) {
    final grouped = <String, List<TeacherListModel>>{};
    final unassigned = <TeacherListModel>[];

    for (final teacher in teachers) {
      final department = _departmentOf(teacher);
      if (department.isEmpty) {
        unassigned.add(teacher);
      } else {
        grouped.putIfAbsent(department, () => []).add(teacher);
      }
    }

    final groups = grouped.entries
        .map(
          (entry) =>
              _TeacherDepartmentGroup(title: entry.key, teachers: entry.value),
        )
        .toList();

    if (unassigned.isNotEmpty) {
      groups.add(
        _TeacherDepartmentGroup(
          title: groups.isEmpty ? '' : localizations.translate('department'),
          teachers: unassigned,
        ),
      );
    }
    return groups;
  }

  String? _schoolNameOf(List<TeacherListModel> teachers) {
    for (final teacher in teachers) {
      final name = teacher.school?.name.trim();
      if (name != null && name.isNotEmpty) return name;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          Consumer<TeachersProvider>(
            builder: (context, provider, child) {
              final visible = _withoutCurrentUser(provider.teachers);
              return CustomAppBar(
                title: localizations.translate('teachers'),
                subtitle: localizeFallbackName(
                  context,
                  _schoolNameOf(provider.teachers),
                ),
                showBackButton: true,
                actions: [
                  AppBarCircleButton(
                    key: const ValueKey('teachers_search_button'),
                    icon: _showSearch
                        ? Icons.close_rounded
                        : Icons.search_rounded,
                    tooltip: localizations.translate('admin_search'),
                    onTap: _toggleSearch,
                  ),
                  AppFilterButton(
                    key: const ValueKey('teachers_filter_button'),
                    tooltip: localizations.translate('admin_filters'),
                    active: _selectedDepartment != _allDepartments,
                    onTap: () => _showDepartmentFilters(
                      _departmentsOf(visible),
                      _searchTeachers(visible).length,
                    ),
                  ),
                ],
              );
            },
          ),
          Expanded(
            child: Consumer<TeachersProvider>(
              builder: (context, provider, child) {
                // Loading state
                if ((_waitingForInitialLoad && provider.teachers.isEmpty) ||
                    (provider.isLoading && provider.teachers.isEmpty)) {
                  return LoadingShimmer.alignedList(
                    itemCount: 5,
                    itemHeight: 72,
                  );
                }

                // Error state
                if (provider.errorMessage != null &&
                    provider.teachers.isEmpty) {
                  return AppRefreshable(
                    onRefresh: () => provider.fetchTeachers(refresh: true),
                    child: ErrorState(
                      message: provider.errorMessage!,
                      onRetry: provider.retry,
                    ),
                  );
                }

                // Empty state
                if (provider.isEmpty) {
                  return AppRefreshable(
                    onRefresh: () => provider.fetchTeachers(refresh: true),
                    child: EmptyState(
                      icon: Icons.school_outlined,
                      message: localizations.translate('no_teachers_found'),
                      subMessage: localizations.translate(
                        'teachers_list_empty',
                      ),
                    ),
                  );
                }

                final visibleTeachers = _withoutCurrentUser(provider.teachers);
                final searchMatched = _searchTeachers(visibleTeachers);
                final departments = _departmentsOf(visibleTeachers);
                final filteredTeachers = _filterTeachers(visibleTeachers);

                return Column(
                  children: [
                    AppCollapsibleSearch(
                      visible: _showSearch,
                      controller: _searchController,
                      focusNode: _searchFocus,
                      hintText: localizations.translate('search_teacher'),
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                      },
                    ),
                    if (departments.isNotEmpty &&
                        _selectedDepartment != _allDepartments)
                      Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: AppFilterChip(
                            label: _selectedDepartment,
                            selected: true,
                            onTap: () => _showDepartmentFilters(
                              departments,
                              searchMatched.length,
                            ),
                          ),
                        ),
                      ),
                    if (provider.isLoading)
                      LinearProgressIndicator(
                        minHeight: 2.h,
                        color: AppColors.primary,
                        backgroundColor: AppColors.borderOf(context),
                      ),
                    Expanded(
                      child: filteredTeachers.isEmpty
                          ? AppRefreshable(
                              onRefresh: () =>
                                  provider.fetchTeachers(refresh: true),
                              child: EmptyState(
                                icon: Icons.search_off_rounded,
                                message: localizations.translate(
                                  'no_teachers_found',
                                ),
                                subMessage: localizations.translate(
                                  'try_different_keywords',
                                ),
                              ),
                            )
                          : NotificationListener<ScrollNotification>(
                              onNotification: (notification) {
                                if (notification is ScrollEndNotification &&
                                    _searchQuery.isEmpty) {
                                  final metrics = notification.metrics;
                                  if (metrics.pixels >=
                                      metrics.maxScrollExtent - 200) {
                                    provider.loadMore();
                                  }
                                }
                                return false;
                              },
                              child: AppRefreshable(
                                onRefresh: () =>
                                    provider.fetchTeachers(refresh: true),
                                child: _buildTeachersList(
                                  provider,
                                  filteredTeachers,
                                  localizations,
                                ),
                              ),
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeachersList(
    TeachersProvider provider,
    List<TeacherListModel> teachers,
    AppLocalizations localizations,
  ) {
    final groups = _groupTeachers(teachers, localizations);

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
      itemCount:
          groups.length +
          (provider.isLoadingMore && _searchQuery.isEmpty ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == groups.length) {
          return Padding(
            padding: EdgeInsets.all(16.w),
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
          );
        }

        final group = groups[index];
        return Padding(
          padding: EdgeInsets.only(bottom: 16.h),
          child: _buildDepartmentGroup(group),
        );
      },
    );
  }

  /// Department heading plus a grouped card of teacher rows.
  Widget _buildDepartmentGroup(_TeacherDepartmentGroup group) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (group.title.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    group.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      height: 18 / 13,
                      letterSpacing: 0.1,
                      color: AppColors.mutedOf(context),
                    ),
                  ),
                ),
                Text(
                  '${group.teachers.length}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    height: 14 / 12,
                    letterSpacing: 0.2,
                    color: AppColors.mutedOf(context),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
        ],
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.borderOf(context)),
            boxShadow: [
              if (!isDark)
                BoxShadow(
                  color: AppColors.darkGreen.withValues(alpha: 0.04),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < group.teachers.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.borderOf(context),
                  ),
                _TeacherRow(
                  teacher: group.teachers[i],
                  onTap: () => _showTeacherDetails(group.teachers[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// Open a centered details dialog for the tapped teacher.
  void _showTeacherDetails(TeacherListModel teacher) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (dialogContext) => _TeacherDetailsDialog(teacher: teacher),
    );
  }
}

/// One department section in the teachers directory.
class _TeacherDepartmentGroup {
  final String title;
  final List<TeacherListModel> teachers;

  const _TeacherDepartmentGroup({required this.title, required this.teachers});
}

/// Single teacher row inside a department card.
class _TeacherRow extends StatelessWidget {
  final TeacherListModel teacher;
  final VoidCallback onTap;

  const _TeacherRow({required this.teacher, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final department = teacher.teacher?.department?.trim();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
              _TeacherAvatar(teacher: teacher, size: 44.w),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizeFallbackName(context, teacher.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        height: 22 / 16,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                    if (department != null && department.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        department,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          height: 18 / 13,
                          letterSpacing: 0.1,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Icon(
                Icons.chevron_right_rounded,
                size: 20.sp,
                color: AppColors.mutedOf(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Centered teacher details card matching home and teachers surfaces.
class _TeacherDetailsDialog extends StatelessWidget {
  final TeacherListModel teacher;

  const _TeacherDetailsDialog({required this.teacher});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final department = teacher.teacher?.department?.trim();
    final specialization = teacher.teacher?.specialization?.trim();
    final bio = teacher.teacher?.bio?.trim();
    final email = teacher.email?.trim();
    final schoolName = localizeFallbackName(
      context,
      teacher.school?.name.trim(),
    );

    final details = <_TeacherDetailItem>[
      if (department != null && department.isNotEmpty)
        _TeacherDetailItem(
          icon: Icons.apartment_outlined,
          label: l10n.translate('department'),
          value: department,
        ),
      if (specialization != null && specialization.isNotEmpty)
        _TeacherDetailItem(
          icon: Icons.auto_awesome_outlined,
          label: l10n.translate('specialization'),
          value: specialization,
        ),
      if (email != null && email.isNotEmpty)
        _TeacherDetailItem(
          icon: Icons.mail_outline_rounded,
          label: l10n.translate('email'),
          value: email,
        ),
      if (bio != null && bio.isNotEmpty)
        _TeacherDetailItem(
          icon: Icons.notes_outlined,
          label: l10n.translate('bio'),
          value: bio,
        ),
    ];

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 400.w,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.borderOf(context)),
            boxShadow: [
              if (!isDark)
                BoxShadow(
                  color: AppColors.darkGreen.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 16.w, 20.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Material(
                    color: isDark ? AppColors.borderDark : AppColors.lightSage,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).pop(),
                      child: SizedBox(
                        width: 32.w,
                        height: 32.w,
                        child: Icon(
                          Icons.close_rounded,
                          size: 18.sp,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ),
                  ),
                ),
                _TeacherAvatar(teacher: teacher, size: 64.w),
                SizedBox(height: 12.h),
                Text(
                  localizeFallbackName(context, teacher.name),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    height: 24 / 18,
                    letterSpacing: -0.15,
                    color: AppColors.inkOf(context),
                  ),
                ),
                if (department != null && department.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    department,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.sp,
                      height: 18 / 13,
                      color: AppColors.mutedOf(context),
                    ),
                  ),
                ],
                if (schoolName.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    schoolName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.sp,
                      height: 16 / 12,
                      color: AppColors.mutedOf(context),
                    ),
                  ),
                ],
                if (details.isNotEmpty) ...[
                  SizedBox(height: 16.h),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: 280.h),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: AppColors.borderOf(context)),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        itemCount: details.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColors.borderOf(context),
                        ),
                        itemBuilder: (context, index) {
                          return _TeacherDetailRow(item: details[index]);
                        },
                      ),
                    ),
                  ),
                ],
                SizedBox(height: 16.h),
                if (AppFeatures.chatEnabled) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              otherUserId: teacher.id,
                              otherUserName: localizeFallbackName(
                                context,
                                teacher.name,
                              ),
                              otherUserAvatar: teacher.avatar,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.chat_bubble_outline_rounded),
                      label: Text(l10n.translate('start_chat')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                ],
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.inkOf(context),
                      side: BorderSide(color: AppColors.borderOf(context)),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(l10n.translate('close')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One labeled field inside the teacher details dialog.
class _TeacherDetailItem {
  final IconData icon;
  final String label;
  final String value;

  const _TeacherDetailItem({
    required this.icon,
    required this.label,
    required this.value,
  });
}

/// Info row used in the teacher details dialog.
class _TeacherDetailRow extends StatelessWidget {
  final _TeacherDetailItem item;

  const _TeacherDetailRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: isDark ? AppColors.borderDark : AppColors.lightSage,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(item.icon, size: 18.sp, color: AppColors.primary),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.mutedOf(context),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  item.value,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    height: 20 / 14,
                    color: AppColors.inkOf(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Circular avatar using the teacher photo, or the first letter of the name.
class _TeacherAvatar extends StatelessWidget {
  final TeacherListModel teacher;
  final double size;

  const _TeacherAvatar({required this.teacher, required this.size});

  @override
  Widget build(BuildContext context) {
    final avatarUrl = ImageUrlHelper.resolveAvatarUrl(teacher.avatar);
    final initial = teacher.name.isNotEmpty
        ? teacher.name[0].toUpperCase()
        : '?';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark ? AppColors.borderDark : AppColors.secondaryContainer;
    final ink = isDark ? AppColors.textDark : AppColors.onSecondaryContainer;

    Widget fallback() {
      return ColoredBox(
        color: fill,
        child: Center(
          child: Text(
            initial,
            style: TextStyle(
              fontSize: size * 0.36,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
        ),
      );
    }

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: avatarUrl.isEmpty
            ? fallback()
            : CachedNetworkImage(
                imageUrl: avatarUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => fallback(),
                errorWidget: (context, url, error) => fallback(),
              ),
      ),
    );
  }
}
