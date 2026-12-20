import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_parents_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_form_models.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_parent.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_parent_detail_provider.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_parent_form_provider.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_parents_provider.dart';

class _FakeParentsService implements AdminParentsService {
  @override
  Future<AdminFormOptions> getParentEditOptions(String id) async =>
      const AdminFormOptions();

  @override
  Future<AdminParent> getParentForEdit(String id) => getParent(id);

  final List<int> parentPages = [];
  Future<AdminParentPage> Function(int page)? onGetParents;
  int getParentCalls = 0;
  String? lastParentId;
  AdminParent? parent;
  Object? getParentError;
  AdminMutationResult mutationResult = const AdminMutationResult(
    id: '5',
    message: 'Saved',
  );
  Object? mutationError;
  bool createCalled = false;
  bool updateCalled = false;
  String? lastUpdateId;
  Map<String, dynamic>? lastFields;

  @override
  Future<AdminParentPage> getParents({int page = 1}) {
    parentPages.add(page);
    final callback = onGetParents;
    if (callback != null) return callback(page);
    return Future.value(AdminParentPage(page: page));
  }

  @override
  Future<AdminParent> getParent(String id) async {
    getParentCalls++;
    lastParentId = id;
    final error = getParentError;
    if (error != null) throw error;
    return parent!;
  }

  @override
  Future<AdminFormOptions> getParentCreateOptions() async {
    return const AdminFormOptions();
  }

  @override
  Future<AdminMutationResult> createParent({
    required Map<String, dynamic> fields,
  }) async {
    createCalled = true;
    lastFields = fields;
    final error = mutationError;
    if (error != null) throw error;
    return mutationResult;
  }

  @override
  Future<AdminMutationResult> updateParent(
    String id, {
    required Map<String, dynamic> fields,
  }) async {
    updateCalled = true;
    lastUpdateId = id;
    lastFields = fields;
    final error = mutationError;
    if (error != null) throw error;
    return mutationResult;
  }
}

AdminParent _parent({
  String id = '1',
  String? fatherName = 'Karim',
  String? phone = '01700000000',
  List<AdminParentChild> children = const [],
}) {
  return AdminParent(
    id: id,
    fatherName: fatherName,
    phone: phone,
    children: children,
  );
}

ApiException _forbidden([String message = 'Forbidden']) {
  return ApiException(
    kind: ApiErrorKind.forbidden,
    statusCode: 403,
    message: message,
  );
}

void main() {
  group('AdminParentsProvider', () {
    test('paginates, dedupes, and filters parents locally', () async {
      final service = _FakeParentsService();
      service.onGetParents = (page) async {
        if (page == 2) {
          return AdminParentPage(
            page: 2,
            total: 3,
            items: [
              _parent(id: '2', fatherName: 'Karim'),
              _parent(id: '3', fatherName: 'Rafiq'),
            ],
          );
        }
        return AdminParentPage(
          page: 1,
          total: 3,
          hasMore: true,
          items: [
            _parent(
              id: '1',
              fatherName: 'Karim',
              children: const [AdminParentChild(id: '11', name: 'Salma')],
            ),
            _parent(id: '2', fatherName: 'Jasim', phone: '01800000000'),
          ],
        );
      };
      final provider = AdminParentsProvider(service: service);

      await provider.initialize();

      expect(provider.parents.map((parent) => parent.id), ['1', '2']);
      expect(provider.total, 3);
      expect(provider.hasMore, isTrue);
      expect(provider.isInitialized, isTrue);

      provider.updateQuery('salma');
      expect(provider.query, 'salma');
      expect(provider.filteredParents.map((parent) => parent.id), ['1']);

      provider.clearQuery();
      expect(provider.query, isEmpty);
      expect(provider.filteredParents, hasLength(2));

      await provider.loadMore();

      expect(service.parentPages, [1, 2]);
      expect(provider.parents.map((parent) => parent.id), ['1', '2', '3']);
      expect(provider.hasMore, isFalse);
    });

    test('marks forbidden load failures and recovers on retry', () async {
      final service = _FakeParentsService();
      service.onGetParents = (page) async {
        if (service.parentPages.length == 1) throw _forbidden();
        return AdminParentPage(page: 1, items: [_parent()]);
      };
      final provider = AdminParentsProvider(service: service);

      await provider.initialize();
      expect(provider.isForbidden, isTrue);
      expect(provider.hasError, isTrue);
      expect(provider.parents, isEmpty);

      await provider.retry();
      expect(provider.isForbidden, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.parents, hasLength(1));
    });
  });

  group('AdminParentDetailProvider', () {
    test('caches parent and refreshes on force', () async {
      final service = _FakeParentsService()..parent = _parent();
      final provider = AdminParentDetailProvider(service: service);

      await provider.load(' 1 ');
      await provider.load('1');
      expect(service.getParentCalls, 1);
      expect(provider.parent?.fatherName, 'Karim');

      await provider.refresh();
      expect(service.getParentCalls, 2);
      expect(provider.parent?.id, '1');
    });

    test('surfaces forbidden failures', () async {
      final service = _FakeParentsService()..getParentError = _forbidden();
      final provider = AdminParentDetailProvider(service: service);

      await provider.load('1');

      expect(provider.parent, isNull);
      expect(provider.isForbidden, isTrue);
      expect(provider.errorMessage, 'Forbidden');
    });
  });

  group('AdminParentFormProvider', () {
    test('switches between create and edit modes', () async {
      final service = _FakeParentsService()..parent = _parent(id: '9');
      final provider = AdminParentFormProvider(service: service);

      await provider.loadForEdit(' 9 ');

      expect(provider.parentId, '9');
      expect(provider.parent?.fatherName, 'Karim');
      expect(provider.isInitialized, isTrue);
      expect(provider.isLoading, isFalse);

      await provider.loadForCreate();

      expect(provider.parentId, isNull);
      expect(provider.parent, isNull);
      expect(provider.isInitialized, isTrue);
    });

    test('saves create/update according to mode and exposes errors', () async {
      final service = _FakeParentsService();
      final provider = AdminParentFormProvider(service: service);

      final created = await provider.save(
        fields: const {'father_name': 'Karim'},
      );
      expect(created?.id, '5');
      expect(service.createCalled, isTrue);
      expect(service.updateCalled, isFalse);
      expect(service.lastFields, {'father_name': 'Karim'});

      service.createCalled = false;
      service.parent = _parent(id: '9');
      await provider.loadForEdit('9');
      final updated = await provider.save(
        fields: const {'father_name': 'Updated'},
      );
      expect(updated?.id, '5');
      expect(service.updateCalled, isTrue);
      expect(service.lastUpdateId, '9');
      expect(service.lastFields, {'father_name': 'Updated'});

      service.mutationError = _forbidden('Update forbidden');
      final failed = await provider.save(fields: const {'phone': '017'});
      expect(failed, isNull);
      expect(provider.isSaving, isFalse);
      expect(provider.saveError, 'Update forbidden');
      expect(provider.isForbidden, isTrue);
    });

    test('handles edit load failure and retry', () async {
      final service = _FakeParentsService()..getParentError = _forbidden();
      final provider = AdminParentFormProvider(service: service);

      await provider.loadForEdit('9');
      expect(provider.parent, isNull);
      expect(provider.hasError, isTrue);
      expect(provider.isForbidden, isTrue);

      service.getParentError = null;
      service.parent = _parent(id: '9');
      await provider.loadForEdit('9');
      expect(provider.hasError, isFalse);
      expect(provider.isForbidden, isFalse);
      expect(provider.parent?.id, '9');
    });
  });
}
