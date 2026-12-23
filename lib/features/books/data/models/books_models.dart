/// Book list response model
class BookListResponse {
  final String parentName;
  final String schoolName;
  final int totalStudents;
  final List<ChildBookList> childrenBookLists;

  BookListResponse({
    required this.parentName,
    required this.schoolName,
    required this.totalStudents,
    required this.childrenBookLists,
  });

  factory BookListResponse.fromJson(Map<String, dynamic> json) {
    return BookListResponse(
      parentName: json['parent_name']?.toString() ?? '',
      schoolName: json['school_name']?.toString() ?? '',
      totalStudents: _asInt(json['total_students']),
      childrenBookLists: (json['children_book_lists'] as List? ?? const [])
          .whereType<Map>()
          .map(
            (item) => ChildBookList.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }
}

/// Child book list model
class ChildBookList {
  final String studentName;
  final String studentId;
  final String classInfo;
  final String academicSession;
  final List<BookInfo> books;

  ChildBookList({
    required this.studentName,
    required this.studentId,
    required this.classInfo,
    required this.academicSession,
    required this.books,
  });

  factory ChildBookList.fromJson(Map<String, dynamic> json) {
    return ChildBookList(
      studentName: json['student_name']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      classInfo: json['class_info']?.toString() ?? '',
      academicSession: json['academic_session']?.toString() ?? '',
      books: (json['books'] as List? ?? const [])
          .whereType<Map>()
          .map((book) => BookInfo.fromJson(Map<String, dynamic>.from(book)))
          .toList(),
    );
  }
}

/// Book information model
class BookInfo {
  final String subject;
  final String bookName;
  final String author;
  final String publisher;
  final String edition;
  final String isMandatory;

  BookInfo({
    required this.subject,
    required this.bookName,
    required this.author,
    required this.publisher,
    required this.edition,
    required this.isMandatory,
  });

  factory BookInfo.fromJson(Map<String, dynamic> json) {
    return BookInfo(
      subject: json['subject']?.toString() ?? '',
      bookName: json['book_name']?.toString() ?? '',
      author: json['author']?.toString() ?? '',
      publisher: json['publisher']?.toString() ?? '',
      edition: json['edition']?.toString() ?? '',
      isMandatory: _parseMandatory(json['is_mandatory']),
    );
  }

  static String _parseMandatory(dynamic value) {
    if (value == null) return '';
    if (value is bool) return value ? 'yes' : 'no';
    final text = value.toString().trim().toLowerCase();
    if (text == 'true' || text == '1') return 'yes';
    if (text == 'false' || text == '0') return 'no';
    return text;
  }

  bool get mandatory {
    final value = isMandatory.trim().toLowerCase();
    return value == 'yes' || value == 'true' || value == '1';
  }
}

int _asInt(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;
