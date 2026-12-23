import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_features.dart';
import '../../../../core/network/token_storage.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/localization/ui_message_localizer.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/phone_dialer.dart';
import '../../../../shared/widgets/app_collapsible_search.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../chat/screens/chat_screen.dart';
import '../data/models/parent_model.dart';
import '../provider/parents_provider.dart';

/// Teacher parents directory. Layout follows the teachers screen:
/// contextual header, search, and grouped rows.
class ParentsScreen extends StatefulWidget {
  const ParentsScreen({super.key});

  @override
  State<ParentsScreen> createState() => _ParentsScreenState();
}

class _ParentsScreenState extends State<ParentsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _showSearch = false;
  int? _currentUserId;
  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserId();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<ParentsProvider>();
      try {
        if (provider.parents.isEmpty && !provider.isLoading) {
          await provider.fetchParents(refresh: true);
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

  void _toggleSearch(ParentsProvider provider) {
    final next = !_showSearch;
    setState(() => _showSearch = next);
    if (!next) {
      _searchController.clear();
      provider.clearSearch();
      _searchFocus.unfocus();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  Future<void> _loadCurrentUserId() async {
    final rawId = await TokenStorage.getUserId();
    if (!mounted) return;
    setState(() {
      _currentUserId = rawId != null ? int.tryParse(rawId) : null;
    });
  }

  List<ParentListModel> _withoutCurrentUser(List<ParentListModel> parents) {
    if (_currentUserId == null) return parents;
    return parents
        .where((parent) => (parent.userId ?? parent.id) != _currentUserId)
        .toList();
  }

  String? _schoolNameOf(List<ParentListModel> parents) {
    for (final parent in parents) {
      final name = parent.school?.name.trim();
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
          Consumer<ParentsProvider>(
            builder: (context, provider, child) {
              return CustomAppBar(
                title: localizations.translate('parents_directory'),
                subtitle: localizeFallbackName(
                  context,
                  _schoolNameOf(provider.parents),
                ),
                showBackButton: true,
                actions: [
                  AppBarCircleButton(
                    key: const ValueKey('parents_search_button'),
                    icon: _showSearch
                        ? Icons.close_rounded
                        : Icons.search_rounded,
                    tooltip: localizations.translate('admin_search'),
                    onTap: () => _toggleSearch(provider),
                  ),
                ],
              );
            },
          ),
          Expanded(
            child: Consumer<ParentsProvider>(
              builder: (context, provider, child) {
                if ((_waitingForInitialLoad && provider.parents.isEmpty) ||
                    (provider.isLoading && provider.parents.isEmpty)) {
                  return LoadingShimmer.alignedList(
                    itemCount: 5,
                    itemHeight: 72,
                  );
                }

                if (provider.errorMessage != null && provider.parents.isEmpty) {
                  return AppRefreshable(
                    onRefresh: () => provider.fetchParents(refresh: true),
                    child: ErrorState(
                      message: provider.errorMessage!,
                      onRetry: provider.retry,
                    ),
                  );
                }

                return Column(
                  children: [
                    if (provider.isLoading)
                      LinearProgressIndicator(
                        minHeight: 2.h,
                        color: AppColors.primary,
                        backgroundColor: AppColors.borderOf(context),
                      ),
                    AppCollapsibleSearch(
                      visible: _showSearch,
                      controller: _searchController,
                      focusNode: _searchFocus,
                      hintText: localizations.translate('search_parent'),
                      isBusy: provider.isSearching,
                      onChanged: provider.searchParents,
                    ),
                    Expanded(
                      child: provider.isEmpty
                          ? AppRefreshable(
                              onRefresh: () =>
                                  provider.fetchParents(refresh: true),
                              child: EmptyState(
                                icon: provider.searchQuery.isNotEmpty
                                    ? Icons.search_off_rounded
                                    : Icons.family_restroom_outlined,
                                message: provider.searchQuery.isNotEmpty
                                    ? localizations.translate(
                                        'no_parents_found',
                                      )
                                    : localizations.translate(
                                        'no_parents_available',
                                      ),
                                subMessage: provider.searchQuery.isNotEmpty
                                    ? localizations.translate(
                                        'try_different_keywords',
                                      )
                                    : localizations.translate(
                                        'parents_list_empty',
                                      ),
                                onAction: provider.searchQuery.isNotEmpty
                                    ? () {
                                        _searchController.clear();
                                        provider.clearSearch();
                                      }
                                    : null,
                                actionLabel: provider.searchQuery.isNotEmpty
                                    ? localizations.translate('clear_search')
                                    : null,
                              ),
                            )
                          : NotificationListener<ScrollNotification>(
                              onNotification: (notification) {
                                if (notification is ScrollEndNotification) {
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
                                    provider.fetchParents(refresh: true),
                                child: _buildParentsList(provider),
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

  Widget _buildParentsList(ParentsProvider provider) {
    final filteredParents = _withoutCurrentUser(provider.parents);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.borderOf(context)),
            boxShadow: [
              if (Theme.of(context).brightness != Brightness.dark)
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
              for (var i = 0; i < filteredParents.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.borderOf(context),
                  ),
                _ParentRow(
                  parent: filteredParents[i],
                  onTap: () => _showParentDetails(filteredParents[i]),
                ),
              ],
            ],
          ),
        ),
        if (provider.isLoadingMore)
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
          ),
      ],
    );
  }

  void _showParentDetails(ParentListModel parent) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (dialogContext) => _ParentDetailsDialog(parent: parent),
    );
  }
}

class _ParentRow extends StatelessWidget {
  final ParentListModel parent;
  final VoidCallback onTap;

  const _ParentRow({required this.parent, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = localizeFallbackName(
      context,
      parent.fatherName.trim().isEmpty ? parent.displayName : parent.fatherName,
    );
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final phone = parent.parentPhone.trim();
    final subtitle =
        parent.motherName.isNotEmpty && parent.motherName != 'Anonymous'
        ? parent.motherName
        : parent.parentPhone;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.borderDark
                      : AppColors.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initial,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.warmWhite
                        : AppColors.onSecondaryContainer,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        height: 22 / 16,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        subtitle,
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
              if (phone.isNotEmpty)
                IconButton(
                  tooltip: l10n.translate('call'),
                  onPressed: () => openPhoneDialer(context, phone),
                  icon: Icon(
                    Icons.call_outlined,
                    size: 20.sp,
                    color: AppColors.primary,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              SizedBox(width: 4.w),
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

class _ParentDetailsDialog extends StatelessWidget {
  final ParentListModel parent;

  const _ParentDetailsDialog({required this.parent});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = localizeFallbackName(context, parent.fatherName);
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final schoolName = localizeFallbackName(
      context,
      parent.school?.name.trim(),
    );

    final details = <_ParentDetailItem>[
      if (parent.motherName.isNotEmpty && parent.motherName != 'Anonymous')
        _ParentDetailItem(
          icon: Icons.person_outline,
          label: l10n.translate('mother_name'),
          value: parent.motherName,
        ),
      if (parent.parentPhone.isNotEmpty)
        _ParentDetailItem(
          icon: Icons.phone_outlined,
          label: l10n.translate('phone'),
          value: parent.parentPhone,
          onTap: () => openPhoneDialer(context, parent.parentPhone),
        ),
      if (parent.address != null && parent.address!.trim().isNotEmpty)
        _ParentDetailItem(
          icon: Icons.location_on_outlined,
          label: l10n.translate('address'),
          value: parent.address!,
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
                Container(
                  width: 64.w,
                  height: 64.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initial,
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.warmWhite
                          : AppColors.onSecondaryContainer,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
                if (schoolName.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    schoolName,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.sp,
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
                          return _ParentDetailRow(item: details[index]);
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
                              otherUserId: parent.userId ?? parent.id,
                              otherUserName: localizeFallbackName(
                                context,
                                parent.fatherName,
                              ),
                              otherUserAvatar: null,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.chat_bubble_outline_rounded),
                      label: Text(l10n.translate('start_chat')),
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

class _ParentDetailItem {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ParentDetailItem({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });
}

class _ParentDetailRow extends StatelessWidget {
  final _ParentDetailItem item;

  const _ParentDetailRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
          if (item.onTap != null)
            IconButton(
              tooltip: l10n.translate('call'),
              onPressed: item.onTap,
              icon: Icon(
                Icons.call_outlined,
                size: 20.sp,
                color: AppColors.primary,
              ),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}
