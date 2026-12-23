// lib/features/notifications/models/notification_model.dart

import 'dart:convert';

class NotificationModel {
  final int id;
  final int userId;
  final String title;
  final String message;
  final String type;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;
  final DateTime updatedAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    this.data,
    required this.isRead,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final createdAt =
        DateTime.tryParse(json['created_at']?.toString() ?? '') ??
        DateTime.tryParse(json['sent_at']?.toString() ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
    final updatedAt =
        DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? createdAt;
    final rawData = json['data'];
    Map<String, dynamic>? data;
    if (rawData is Map) {
      data = Map<String, dynamic>.from(rawData);
    } else if (rawData is String && rawData.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawData);
        if (decoded is Map) data = Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    final rawRead = json['is_read'] ?? json['read'];
    final isRead =
        rawRead == true ||
        rawRead == 1 ||
        rawRead?.toString().toLowerCase() == 'true' ||
        rawRead?.toString() == '1';

    return NotificationModel(
      id: _parseInt(json['id']),
      userId: _parseInt(json['user_id']),
      title: (json['title'] ?? json['subject'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      data: data,
      isRead: isRead,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'message': message,
      'type': type,
      'data': data,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class NotificationResponse {
  final List<NotificationModel> notifications;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int unreadCount;

  NotificationResponse({
    required this.notifications,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.unreadCount,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    // PathShala Bondhu API response structure
    final rawNotifications = json['notifications'];
    final notificationsData = rawNotifications is Map
        ? Map<String, dynamic>.from(rawNotifications)
        : const <String, dynamic>{};
    final items = notificationsData['data'];

    return NotificationResponse(
      notifications: (items is List ? items : const [])
          .whereType<Map>()
          .map(
            (item) =>
                NotificationModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
      currentPage: _parseInt(notificationsData['current_page'], fallback: 1),
      lastPage: _parseInt(notificationsData['last_page'], fallback: 1),
      perPage: _parseInt(notificationsData['per_page'], fallback: 20),
      total: _parseInt(notificationsData['total']),
      unreadCount: 0, // Will be fetched separately
    );
  }
}

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
