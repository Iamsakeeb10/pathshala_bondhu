import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/log_redactor.dart';

void main() {
  test('redacts sensitive values recursively', () {
    final redacted = LogRedactor.redact({
      'Authorization': 'Bearer secret-token',
      'user': {
        'name': 'School Manager',
        'email': 'manager@example.com',
        'password': 'secret',
        'phone': '01700000000',
      },
      'items': [
        {'access_token': 'abc', 'label': 'Dashboard'},
      ],
    });

    expect(redacted['Authorization'], '[redacted]');
    expect(redacted['user']['name'], 'School Manager');
    expect(redacted['user']['email'], '[redacted]');
    expect(redacted['user']['password'], '[redacted]');
    expect(redacted['user']['phone'], '[redacted]');
    expect(redacted['items'][0]['access_token'], '[redacted]');
    expect(redacted['items'][0]['label'], 'Dashboard');
  });

  test('redacts multipart fields and keeps file metadata', () {
    final formData = FormData.fromMap({
      'name': 'School Manager',
      'password': 'secret',
      'device_id': 'fcm-token',
      'logo': MultipartFile.fromBytes([1, 2, 3], filename: 'logo.png'),
    });

    final redacted = LogRedactor.redact(formData);

    expect(redacted['fields']['name'], 'School Manager');
    expect(redacted['fields']['password'], '[redacted]');
    expect(redacted['fields']['device_id'], '[redacted]');
    expect(redacted['files'], [
      {'field': 'logo', 'filename': 'logo.png'},
    ]);
  });

  test('truncates long non-sensitive strings', () {
    final redacted = LogRedactor.redact('a' * 600);
    expect(redacted.length, 503);
    expect(redacted.endsWith('...'), isTrue);
  });
}
