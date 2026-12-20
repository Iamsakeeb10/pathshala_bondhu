import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/dio_client.dart';

void main() {
  test('builds multipart data with fields, files, and method override', () {
    final logo = MultipartFile.fromBytes([1, 2, 3], filename: 'logo.png');
    final formData = DioClient.buildMultipartFormData(
      fields: {'name': 'Demo School', 'is_active': true, 'optional': null},
      files: {'logo': logo},
      methodOverride: 'put',
    );

    final fields = {
      for (final entry in formData.fields) entry.key: entry.value,
    };

    expect(fields['name'], 'Demo School');
    expect(fields['is_active'], 'true');
    expect(fields['_method'], 'PUT');
    expect(fields.containsKey('optional'), isFalse);
    expect(formData.files, hasLength(1));
    expect(formData.files.single.key, 'logo');
    expect(formData.files.single.value.filename, 'logo.png');
  });

  test('supports multiple files for one field', () {
    final formData = DioClient.buildMultipartFormData(
      fields: const {'title': 'Upload'},
      files: {
        'attachments': [
          MultipartFile.fromBytes([1], filename: 'one.pdf'),
          MultipartFile.fromBytes([2], filename: 'two.pdf'),
        ],
      },
    );

    expect(formData.files.map((entry) => entry.value.filename), [
      'one.pdf',
      'two.pdf',
    ]);
  });
}
