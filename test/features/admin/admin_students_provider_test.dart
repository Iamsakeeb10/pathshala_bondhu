import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_students_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_admission.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_form_models.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_parent.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_student.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_admission_form_provider.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_admissions_provider.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_student_detail_provider.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_student_edit_provider.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_students_provider.dart';

class _FakeStudentsService implements AdminStudentsService {
  @override
  Future<List<AdminOption>> getClasses() async => const [];

  final List<Map<String, dynamic>> studentRequests = [];
  Future<AdminStudentPage> Function(
    String? search,
    String? classId,
    String status,
    int page,
  )?
  onGetStudents;
  AdminStudent? student;
  Object? getStudentError;
  int getStudentCalls = 0;
  String? lastStudentId;

  AdminFormOptions createStudentOptions = const AdminFormOptions();
  Object? createStudentOptionsError;
  AdminFormOptions editStudentOptions = const AdminFormOptions();
  Object? editStudentOptionsError;
  int editStudentOptionsCalls = 0;
  String? lastEditStudentOptionsId;

  AdminFormOptions admissionCreateOptions = const AdminFormOptions();
  Object? admissionCreateOptionsError;
  AdminFormOptions admissionEditOptions = const AdminFormOptions();
  Object? admissionEditOptionsError;
  AdminAdmission? admission;
  Object? getAdmissionError;
  final List<int> admissionPages = [];
  Future<AdminAdmissionPage> Function(int page)? onGetAdmissions;

  AdminMutationResult mutationResult = const AdminMutationResult(
    id: 'new-id',
    message: 'Saved',
  );
  Object? mutationError;

  Map<String, dynamic>? lastCreateStudentFields;
  MultipartFile? lastCreateStudentAvatar;
  String? lastUpdateStudentId;
  Map<String, dynamic>? lastUpdateStudentFields;
  MultipartFile? lastUpdateStudentAvatar;
  Map<String, dynamic>? lastCreateAdmissionFields;
  List<Map<String, dynamic>>? lastCreateAdmissionFeeItems;
  MultipartFile? lastCreateAdmissionAvatar;
  String? lastUpdateAdmissionId;
  Map<String, dynamic>? lastUpdateAdmissionFields;
  List<Map<String, dynamic>>? lastUpdateAdmissionFeeItems;

  @override
  Future<AdminStudentPage> getStudents({
    String? search,
    String? classId,
    String status = 'current',
    int page = 1,
  }) {
    studentRequests.add({
      'search': search,
      'classId': classId,
      'status': status,
      'page': page,
    });
    final callback = onGetStudents;
    if (callback != null) return callback(search, classId, status, page);
    return Future.value(const AdminStudentPage());
  }

  @override
  Future<AdminStudent> getStudent(String id) async {
    getStudentCalls++;
    lastStudentId = id;
    final error = getStudentError;
    if (error != null) throw error;
    return student!;
  }

  @override
  Future<AdminFormOptions> getStudentCreateOptions() async {
    final error = createStudentOptionsError;
    if (error != null) throw error;
    return createStudentOptions;
  }

  @override
  Future<AdminFormOptions> getStudentEditOptions(String id) async {
    editStudentOptionsCalls++;
    lastEditStudentOptionsId = id;
    final error = editStudentOptionsError;
    if (error != null) throw error;
    return editStudentOptions;
  }

  @override
  Future<AdminMutationResult> createStudent({
    required Map<String, dynamic> fields,
    MultipartFile? avatar,
  }) async {
    lastCreateStudentFields = fields;
    lastCreateStudentAvatar = avatar;
    final error = mutationError;
    if (error != null) throw error;
    return mutationResult;
  }

  @override
  Future<AdminMutationResult> updateStudent(
    String id, {
    required Map<String, dynamic> fields,
    MultipartFile? avatar,
  }) async {
    lastUpdateStudentId = id;
    lastUpdateStudentFields = fields;
    lastUpdateStudentAvatar = avatar;
    final error = mutationError;
    if (error != null) throw error;
    return mutationResult;
  }

  @override
  Future<List<AdminParent>> searchParents(String query) async => const [];

  @override
  Future<AdminAdmissionPage> getAdmissions({int page = 1}) async {
    admissionPages.add(page);
    final callback = onGetAdmissions;
    if (callback != null) return callback(page);
    return AdminAdmissionPage(page: page);
  }

  @override
  Future<AdminAdmission> getAdmission(String id) async {
    final error = getAdmissionError;
    if (error != null) throw error;
    return admission!;
  }

  @override
  Future<AdminFormOptions> getAdmissionCreateOptions() async {
    final error = admissionCreateOptionsError;
    if (error != null) throw error;
    return admissionCreateOptions;
  }

  @override
  Future<AdminFormOptions> getAdmissionEditOptions(String id) async {
    final error = admissionEditOptionsError;
    if (error != null) throw error;
    return admissionEditOptions;
  }

  @override
  Future<AdminMutationResult> createAdmission({
    required Map<String, dynamic> fields,
    required List<Map<String, dynamic>> feeItems,
    MultipartFile? avatar,
  }) async {
    lastCreateAdmissionFields = fields;
    lastCreateAdmissionFeeItems = feeItems;
    lastCreateAdmissionAvatar = avatar;
    final error = mutationError;
    if (error != null) throw error;
    return mutationResult;
  }

  @override
  Future<AdminMutationResult> updateAdmission(
    String id, {
    required Map<String, dynamic> fields,
    required List<Map<String, dynamic>> feeItems,
  }) async {
    lastUpdateAdmissionId = id;
    lastUpdateAdmissionFields = fields;
    lastUpdateAdmissionFeeItems = feeItems;
    final error = mutationError;
    if (error != null) throw error;
    return mutationResult;
  }
}

AdminStudent _student({
  String id = '1',
  String name = 'Rahim',
  String? classId,
  String? className,
  String? rollNo,
}) {
  return AdminStudent(
    id: id,
    name: name,
    classId: classId,
    className: className,
    rollNo: rollNo,
    raw: {'id': id, 'name': name},
  );
}

AdminAdmission _admission({String id = '21', String? studentId}) {
  return AdminAdmission(
    id: id,
    studentId: studentId ?? '1',
    studentName: 'Rahim',
    admissionDate: '2026-01-02',
    feeItems: const [AdminAdmissionFeeLine(feeTypeId: '5', amount: 1000)],
  );
}

ApiException _forbidden([String message = 'Access denied']) {
  return ApiException(
    kind: ApiErrorKind.forbidden,
    statusCode: 403,
    message: message,
  );
}

void main() {
  group('AdminStudentsProvider', () {
    test(
      'paginates, dedupes, exposes class options, and refreshes filters',
      () async {
        final service = _FakeStudentsService();
        service.onGetStudents = (search, classId, status, page) async {
          if (search == 'Rahim') {
            return AdminStudentPage(
              page: 1,
              total: 1,
              items: [_student(id: '9', name: 'Rahim Search')],
            );
          }
          if (page == 2) {
            return AdminStudentPage(
              page: 2,
              total: 4,
              items: [
                _student(
                  id: '2',
                  name: 'Salma',
                  classId: '1',
                  className: 'Class Z',
                ),
                _student(
                  id: '3',
                  name: 'Nabil',
                  classId: '3',
                  className: 'Class B',
                ),
              ],
            );
          }
          return AdminStudentPage(
            page: 1,
            total: 4,
            hasMore: true,
            items: [
              _student(
                id: '1',
                name: 'Rahim',
                classId: '2',
                className: 'Class A',
              ),
              _student(
                id: '2',
                name: 'Salma',
                classId: '1',
                className: 'Class Z',
              ),
            ],
          );
        };
        final provider = AdminStudentsProvider(service: service);

        await provider.initialize();

        expect(service.studentRequests, [
          {'search': '', 'classId': null, 'status': 'current', 'page': 1},
        ]);
        expect(provider.students.map((student) => student.id), ['1', '2']);
        expect(provider.total, 4);
        expect(provider.hasMore, isTrue);
        expect(provider.isInitialized, isTrue);
        expect(provider.isLoading, isFalse);
        expect(provider.classOptions.map((option) => option.label), [
          'Class A',
          'Class Z',
        ]);
        expect(provider.classOptions.map((option) => option.id), ['2', '1']);

        await provider.loadMore();

        expect(service.studentRequests.last['page'], 2);
        expect(provider.students.map((student) => student.id), ['1', '2', '3']);
        expect(provider.hasMore, isFalse);
        expect(provider.classOptions.map((option) => option.label), [
          'Class A',
          'Class B',
          'Class Z',
        ]);

        await provider.updateQuery(' Rahim ');
        expect(provider.query, 'Rahim');
        expect(service.studentRequests.last, {
          'search': 'Rahim',
          'classId': null,
          'status': 'current',
          'page': 1,
        });
        expect(provider.students.single.name, 'Rahim Search');

        await provider.updateClassFilter('3');
        await provider.updateStatus('left');
        expect(
          service.studentRequests.any(
            (request) =>
                request['search'] == 'Rahim' &&
                request['classId'] == '3' &&
                request['status'] == 'left' &&
                request['page'] == 1,
          ),
          isTrue,
        );
        expect(service.studentRequests.last, {
          'search': 'Rahim',
          'classId': '3',
          'status': 'current',
          'page': 1,
        });

        await provider.clearFilters();
        expect(provider.query, isEmpty);
        expect(provider.classId, isNull);
        expect(provider.status, 'current');
        expect(service.studentRequests.last, {
          'search': '',
          'classId': null,
          'status': 'current',
          'page': 1,
        });
      },
    );

    test(
      'separates students with a leaving date into the Left filter',
      () async {
        final service = _FakeStudentsService();
        final dummy = AdminStudent.fromJson({
          'id': 41,
          'name': 'Dummy',
          'roll_no': 44,
          'class': 'Class Four',
          'left_on': '2026-12-22',
        });
        final current = AdminStudent.fromJson({
          'id': 40,
          'name': 'Mobi student with fee',
          'left_on': null,
        });
        final rakib = AdminStudent.fromJson({
          'id': 13,
          'name': 'Rakib Hasan',
          'left_on': '2026-12-17',
        });
        service.onGetStudents = (search, classId, status, page) async {
          if (status == 'left') {
            return AdminStudentPage(page: 1, total: 1, items: [rakib]);
          }
          if (page == 2) {
            return AdminStudentPage(
              page: 2,
              items: [
                AdminStudent.fromJson({
                  'id': 42,
                  'name': 'Later left student',
                  'left_on': '2026-12-20',
                }),
              ],
            );
          }
          return AdminStudentPage(
            page: 1,
            hasMore: true,
            items: [dummy, current],
          );
        };
        final provider = AdminStudentsProvider(service: service);

        expect(dummy.isLeft, isTrue);
        expect(current.isLeft, isFalse);

        await provider.initialize();
        expect(provider.students.map((student) => student.id), ['40']);

        await provider.updateStatus('left');
        expect(provider.students.map((student) => student.name), [
          'Rakib Hasan',
          'Dummy',
          'Later left student',
        ]);
        expect(provider.hasMore, isFalse);
        expect(provider.students.every((student) => student.isLeft), isTrue);
      },
    );

    test('marks forbidden failures and recovers on retry', () async {
      final service = _FakeStudentsService();
      service.onGetStudents = (search, classId, status, page) async {
        if (service.studentRequests.length == 1) {
          throw _forbidden('Students forbidden');
        }
        return AdminStudentPage(page: 1, total: 1, items: [_student()]);
      };
      final provider = AdminStudentsProvider(service: service);

      await provider.initialize();

      expect(provider.isInitialized, isTrue);
      expect(provider.hasError, isTrue);
      expect(provider.isForbidden, isTrue);
      expect(provider.errorMessage, 'Students forbidden');
      expect(provider.students, isEmpty);

      await provider.retry();

      expect(provider.hasError, isFalse);
      expect(provider.isForbidden, isFalse);
      expect(provider.students, hasLength(1));
    });
  });

  group('AdminStudentDetailProvider', () {
    test('caches loaded student until refreshed or forced', () async {
      final service = _FakeStudentsService()..student = _student();
      final provider = AdminStudentDetailProvider(service: service);

      await provider.load(' 1 ');
      await provider.load('1');
      expect(service.getStudentCalls, 1);
      expect(provider.student?.name, 'Rahim');

      await provider.refresh();
      expect(service.getStudentCalls, 2);
      expect(provider.isLoading, isFalse);
    });

    test('surfaces forbidden failures', () async {
      final service = _FakeStudentsService()
        ..getStudentError = _forbidden('Forbidden');
      final provider = AdminStudentDetailProvider(service: service);

      await provider.load('1');

      expect(provider.student, isNull);
      expect(provider.isForbidden, isTrue);
      expect(provider.errorMessage, 'Forbidden');
    });
  });

  group('AdminStudentEditProvider', () {
    test(
      'falls back to current student values when edit options fail',
      () async {
        final service = _FakeStudentsService()
          ..student = _student()
          ..editStudentOptionsError = _forbidden('Options forbidden');
        final provider = AdminStudentEditProvider(service: service);

        await provider.load('1');

        expect(service.lastEditStudentOptionsId, '1');
        expect(provider.student?.name, 'Rahim');
        expect(provider.options.currentValues, {'id': '1', 'name': 'Rahim'});
        expect(provider.hasError, isFalse);
      },
    );

    test('saves update and exposes save errors', () async {
      final service = _FakeStudentsService()..student = _student();
      final provider = AdminStudentEditProvider(service: service);
      await provider.load('1');
      final avatar = MultipartFile.fromBytes([1], filename: 'a.png');

      final result = await provider.save(
        fields: const {'name': 'Updated'},
        avatar: avatar,
      );

      expect(result?.id, 'new-id');
      expect(service.lastUpdateStudentId, '1');
      expect(service.lastUpdateStudentFields, {'name': 'Updated'});
      expect(service.lastUpdateStudentAvatar, same(avatar));

      service.mutationError = _forbidden('Update forbidden');
      final failed = await provider.save(fields: const {'name': 'Again'});
      expect(failed, isNull);
      expect(provider.isSaving, isFalse);
      expect(provider.saveError, 'Update forbidden');
      expect(provider.isForbidden, isTrue);
    });
  });

  group('AdminAdmissionFormProvider', () {
    test(
      'loadForCreate merges options and tolerates enrollment failure',
      () async {
        final service = _FakeStudentsService()
          ..admissionCreateOptions = const AdminFormOptions(
            classes: [AdminOption(id: '1', label: 'Class One')],
            feeTypes: [AdminOption(id: '5', label: 'Admission Fee')],
          )
          ..createStudentOptions = const AdminFormOptions(
            classes: [
              AdminOption(id: '1', label: 'Duplicate'),
              AdminOption(id: '2', label: 'Class Two'),
            ],
            sessions: [AdminOption(id: '7', label: '2026')],
            students: [AdminOption(id: '4', label: 'Existing Student')],
          );
        final provider = AdminAdmissionFormProvider(service: service);

        await provider.loadForCreate();

        expect(provider.admission, isNull);
        expect(provider.options.classes.map((option) => option.label), [
          'Class One',
          'Class Two',
        ]);
        expect(provider.options.feeTypes.single.label, 'Admission Fee');
        expect(provider.options.sessions.single.label, '2026');
        expect(provider.studentChoices.map((option) => option.id), ['4']);

        service.createStudentOptionsError = ApiException(
          kind: ApiErrorKind.notFound,
          message: 'No options',
        );
        await provider.loadForCreate();
        expect(provider.options.classes.single.label, 'Class One');
        expect(provider.options.sessions, isEmpty);
      },
    );

    test('searchStudents merges choices and dedupes by id', () async {
      final service = _FakeStudentsService()
        ..admissionCreateOptions = const AdminFormOptions(
          students: [AdminOption(id: '4', label: 'Existing')],
        )
        ..createStudentOptions = const AdminFormOptions()
        ..onGetStudents = (search, classId, status, page) async {
          return AdminStudentPage(
            page: 1,
            items: [
              _student(
                id: '4',
                name: 'Existing',
                classId: '1',
                className: 'Class One',
              ),
              _student(id: '5', name: 'New Search', rollNo: '12'),
            ],
          );
        };
      final provider = AdminAdmissionFormProvider(service: service);
      await provider.loadForCreate();

      await provider.searchStudents('New');

      expect(service.studentRequests.last['search'], 'New');
      expect(provider.studentChoices.map((option) => option.id), ['4', '5']);
      expect(provider.studentChoices.last.subtitle, contains('Roll 12'));
    });

    test(
      'routes new-student submissions without fees to createStudent',
      () async {
        final service = _FakeStudentsService();
        final provider = AdminAdmissionFormProvider(service: service);

        final result = await provider.submit(
          newStudent: true,
          enrollmentFields: const {'name': 'Rahim', 'class_id': 3},
          admissionDate: '',
          feeItems: const [],
        );

        expect(result?.id, 'new-id');
        expect(service.lastCreateStudentFields, {
          'name': 'Rahim',
          'class_id': 3,
        });
        expect(service.lastCreateAdmissionFields, isNull);
        expect(provider.isSaving, isFalse);
        expect(provider.lastResult, same(result));
      },
    );

    test('rejects existing-student admission without fee lines', () async {
      final service = _FakeStudentsService();
      final provider = AdminAdmissionFormProvider(service: service);

      final result = await provider.submit(
        newStudent: false,
        enrollmentFields: const {},
        existingStudentId: '4',
        admissionDate: '2026-01-02',
        feeItems: const [],
      );

      expect(result, isNull);
      expect(service.lastCreateAdmissionFields, isNull);
      expect(
        provider.saveError,
        'Choose at least one fee line to record an admission for an existing student.',
      );
    });

    test('routes fee-bearing admissions and validates fee lines', () async {
      final service = _FakeStudentsService();
      final provider = AdminAdmissionFormProvider(service: service);
      final avatar = MultipartFile.fromBytes([1], filename: 'a.png');
      final fees = [
        {'fee_type_id': '5', 'amount': 500},
      ];

      final invalid = await provider.submit(
        newStudent: true,
        enrollmentFields: const {'name': 'Rahim'},
        admissionDate: '2026-01-02',
        feeItems: const [
          {'fee_type_id': '5', 'amount': -1},
        ],
      );
      expect(invalid, isNull);
      expect(service.lastCreateAdmissionFields, isNull);
      expect(provider.saveError, isNotNull);

      final created = await provider.submit(
        newStudent: true,
        enrollmentFields: const {'name': 'Rahim', 'class_id': 3},
        admissionDate: ' 2026-01-02 ',
        notes: ' Note ',
        feeItems: fees,
        avatar: avatar,
      );
      expect(created?.id, 'new-id');
      expect(service.lastCreateAdmissionFields, {
        'student_mode': 'new',
        'name': 'Rahim',
        'class_id': 3,
        'admission_date': '2026-01-02',
        'notes': 'Note',
      });
      expect(service.lastCreateAdmissionFeeItems, fees);
      expect(service.lastCreateAdmissionAvatar, same(avatar));

      await provider.submit(
        newStudent: false,
        enrollmentFields: const {'name': 'Ignored'},
        existingStudentId: ' 4 ',
        admissionDate: '2026-01-03',
        feeItems: fees,
      );
      expect(service.lastCreateAdmissionFields, {
        'student_mode': 'existing',
        'student_id': '4',
        'admission_date': '2026-01-03',
      });
    });

    test('loads admission for edit and validates update submissions', () async {
      final service = _FakeStudentsService()
        ..admission = _admission()
        ..admissionEditOptions = const AdminFormOptions(
          classes: [AdminOption(id: '1', label: 'Class One')],
        );
      final provider = AdminAdmissionFormProvider(service: service);

      await provider.loadForEdit(' 21 ');

      expect(provider.admissionId, '21');
      expect(provider.admission?.id, '21');
      expect(provider.options.classes.single.label, 'Class One');

      final missingFees = await provider.submitEdit(
        studentId: '1',
        admissionDate: '2026-01-02',
        feeItems: const [],
      );
      expect(missingFees, isNull);
      expect(service.lastUpdateAdmissionId, isNull);

      final fees = [
        {'fee_type_id': '5', 'amount': 1200},
      ];
      final updated = await provider.submitEdit(
        studentId: ' 1 ',
        admissionDate: ' 2026-01-03 ',
        notes: ' Updated ',
        feeItems: fees,
      );

      expect(updated?.id, 'new-id');
      expect(service.lastUpdateAdmissionId, '21');
      expect(service.lastUpdateAdmissionFields, {
        'student_id': '1',
        'admission_date': '2026-01-03',
        'notes': 'Updated',
      });
      expect(service.lastUpdateAdmissionFeeItems, fees);
    });

    test(
      'loadForEdit falls back to create options when edit options fail',
      () async {
        final service = _FakeStudentsService()
          ..admission = _admission()
          ..admissionEditOptionsError = _forbidden('No edit options')
          ..admissionCreateOptions = const AdminFormOptions(
            sessions: [AdminOption(id: '1', label: '2026')],
          );
        final provider = AdminAdmissionFormProvider(service: service);

        await provider.loadForEdit('21');

        expect(provider.admission?.id, '21');
        expect(provider.options.sessions.single.label, '2026');
        expect(provider.hasError, isFalse);
      },
    );
  });

  group('AdminAdmissionsProvider', () {
    test('paginates and dedupes admission history', () async {
      final service = _FakeStudentsService();
      service.onGetAdmissions = (page) async {
        if (page == 2) {
          return AdminAdmissionPage(
            page: 2,
            total: 3,
            items: [
              _admission(id: '22'),
              _admission(id: '23', studentId: '2'),
            ],
          );
        }
        return AdminAdmissionPage(
          page: 1,
          total: 3,
          hasMore: true,
          items: [
            _admission(id: '21'),
            _admission(id: '22'),
          ],
        );
      };
      final provider = AdminAdmissionsProvider(service: service);

      await provider.initialize();

      expect(provider.isInitialized, isTrue);
      expect(provider.admissions.map((admission) => admission.id), [
        '21',
        '22',
      ]);
      expect(provider.total, 3);
      expect(provider.hasMore, isTrue);

      await provider.loadMore();

      expect(service.admissionPages, [1, 2]);
      expect(provider.admissions.map((admission) => admission.id), [
        '21',
        '22',
        '23',
      ]);
      expect(provider.hasMore, isFalse);
      expect(provider.isLoadingMore, isFalse);
    });

    test('marks forbidden failures and keeps them retryable', () async {
      final service = _FakeStudentsService();
      service.onGetAdmissions = (page) async {
        if (service.admissionPages.length == 1) throw _forbidden();
        return AdminAdmissionPage(page: 1, items: [_admission()]);
      };
      final provider = AdminAdmissionsProvider(service: service);

      await provider.initialize();
      expect(provider.isForbidden, isTrue);
      expect(provider.admissions, isEmpty);

      await provider.retry();
      expect(provider.isForbidden, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.admissions, hasLength(1));
    });
  });
}
