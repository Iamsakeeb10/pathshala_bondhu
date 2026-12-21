import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/services/admin_leave_service.dart';
import '../models/admin_daily_work.dart';
import '../presentation/widgets/admin_daily_widgets.dart';

class AdminLeaveListProvider extends ChangeNotifier {
  final AdminLeaveService service;

  AdminLeaveListProvider({
    required this.service,
    this.status = 'pending',
    this.who = 'all',
    this.studentId,
  });

  String status;
  String who;
  String? studentId;

  List<AdminLeave> items = const [];
  bool isLoading = false;
  bool isLoadingMore = false;
  bool isInitialized = false;
  bool isForbidden = false;
  String? errorMessage;
  String? loadMoreError;
  bool hasMore = false;
  int page = 1;
  int _generation = 0;
  bool _disposed = false;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  List<AdminLeave> get visibleItems {
    return items
        .where((leave) {
          if (status != 'all' &&
              leave.status.isNotEmpty &&
              leave.status != status) {
            if (!(status == 'cancelled' && leave.status == 'canceled')) {
              return false;
            }
          }
          if (who != 'all' &&
              (leave.who ?? '').isNotEmpty &&
              leave.who != who) {
            return false;
          }
          if ((studentId ?? '').isNotEmpty &&
              leave.who == 'student' &&
              (leave.personId ?? '').isNotEmpty &&
              leave.personId != studentId) {
            return false;
          }
          if ((studentId ?? '').isNotEmpty && leave.who == 'teacher')
            return false;
          return true;
        })
        .toList(growable: false);
  }

  Future<void> load({bool more = false}) async {
    if (more && (isLoading || isLoadingMore || !hasMore)) return;
    final generation = more ? _generation : ++_generation;
    final target = more ? page + 1 : 1;
    if (more) {
      isLoadingMore = true;
      loadMoreError = null;
    } else {
      isLoading = true;
    }
    _notify();
    try {
      AdminLeavePage result;
      if ((studentId ?? '').isNotEmpty && !more) {
        final loaded = <AdminLeave>[];
        final seen = <String>{};
        var pageNumber = 1;
        var hasMorePages = true;
        while (hasMorePages && pageNumber <= 50) {
          final current = await service.getLeaves(
            status: status,
            who: who,
            studentId: studentId,
            page: pageNumber,
          );
          for (final item in current.items) {
            if (seen.add(item.id)) loaded.add(item);
          }
          hasMorePages =
              current.info.hasMore &&
              current.items.isNotEmpty &&
              current.info.page >= pageNumber;
          pageNumber++;
        }
        result = AdminLeavePage(
          items: loaded,
          info: AdminPageInfo(page: 1, total: loaded.length, hasMore: false),
        );
      } else {
        result = await service.getLeaves(
          status: status,
          who: who,
          studentId: studentId,
          page: target,
        );
      }
      if (generation != _generation) return;
      if (more) {
        final ids = items.map((item) => item.id).toSet();
        items = [...items, ...result.items.where((item) => ids.add(item.id))];
      } else {
        items = result.items;
      }
      page = result.info.page;
      hasMore = result.info.hasMore;
      isLoading = false;
      isLoadingMore = false;
      isInitialized = true;
      isForbidden = false;
      errorMessage = null;
      loadMoreError = null;
      _notify();
    } catch (error) {
      if (generation != _generation) return;
      final apiError = error is ApiException
          ? error
          : AdminApiHelperFallback.unexpected;
      isLoading = false;
      isLoadingMore = false;
      isInitialized = true;
      if (more) {
        loadMoreError = apiError.message;
      } else {
        errorMessage = apiError.message;
        isForbidden = apiError.isForbidden;
        if (apiError.isForbidden) items = const [];
      }
      _notify();
    }
  }
}

class AdminLeaveBalanceProvider extends ChangeNotifier {
  final AdminLeaveService service;

  AdminLeaveBalanceProvider({required this.service});

  List<AdminLeaveBalance> items = const [];
  bool isLoading = false;
  bool isInitialized = false;
  bool isForbidden = false;
  String? errorMessage;
  int _generation = 0;
  bool _disposed = false;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    final generation = ++_generation;
    isLoading = true;
    _notify();
    try {
      final result = await service.getBalances();
      if (generation != _generation) return;
      items = result;
      isLoading = false;
      isInitialized = true;
      isForbidden = false;
      errorMessage = null;
    } catch (error) {
      if (generation != _generation) return;
      final apiError = error is ApiException
          ? error
          : AdminApiHelperFallback.unexpected;
      isLoading = false;
      isInitialized = true;
      isForbidden = apiError.isForbidden;
      errorMessage = apiError.message;
      if (items.isEmpty || apiError.isForbidden) {
        if (apiError.isForbidden) items = const [];
      }
    }
    _notify();
  }
}
