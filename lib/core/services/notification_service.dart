// lib/core/services/notification_service.dart

import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_features.dart';
import '../../app/constants/user_role.dart';
import '../../app/router/root_navigator_key.dart';
import '../../core/network/token_storage.dart';
import '../../features/admin/data/services/admin_auth_service.dart';
import '../../features/auth/data/services/auth_service.dart';
import '../../features/chat/providers/conversations_provider.dart';
import '../../features/notifications/providers/notification_provider.dart';
import '../../firebase_options.dart';
import '../../shared/localization/app_localizations.dart';
import '../../shared/utils/app_colors.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // For notification + data payloads, Android displays the notification itself
  // while the app is backgrounded or killed. Do not create a local notification
  // here, or the user would see duplicates.
  //
  // Data-only background fallback is intentionally not implemented until the
  // backend confirms it sends data-only messages.
  debugPrint('Background message received: ${message.messageId}');
}

/// Notification callback data model
class NotificationPayload {
  final String? route;
  final Map<String, dynamic>? data;

  NotificationPayload({this.route, this.data});

  factory NotificationPayload.fromJson(String jsonString) {
    try {
      final map = jsonDecode(jsonString) as Map<String, dynamic>;
      final data = map['data'] != null
          ? Map<String, dynamic>.from(map['data'])
          : <String, dynamic>{};
      return NotificationPayload(route: map['route'] as String?, data: data);
    } catch (e) {
      return NotificationPayload(route: null, data: <String, dynamic>{});
    }
  }

  String toJson() {
    return jsonEncode({'route': route, 'data': data});
  }
}

/// Notification types enum
enum NotificationType {
  general,
  feePayment,
  attendance,
  result,
  announcement,
  reminder,
  system,
}

/// Channel configuration
class NotificationChannelConfig {
  final String id;
  final String name;
  final String description;
  final Importance importance;
  final Priority priority;
  final bool playSound;
  final bool enableVibration;
  final String? sound;

  const NotificationChannelConfig({
    required this.id,
    required this.name,
    required this.description,
    this.importance = Importance.high,
    this.priority = Priority.high,
    this.playSound = true,
    this.enableVibration = true,
    this.sound,
  });
}

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // Callback for handling notification taps
  static Function(NotificationPayload)? _onNotificationTap;

  // Track shown notification IDs to prevent duplicates
  static final Set<String> _shownNotificationIds = {};

  // FCM token refresh listener (only one per app process)
  static StreamSubscription<String>? _tokenRefreshSubscription;

  // Track app start state
  static bool isColdStart = true;
  static bool isNotificationLaunch = false;

  static String? pendingRoute;
  static bool isAppReady = false;

  /// Channel labels follow the saved app language. Default is Bangla.
  static Map<NotificationType, NotificationChannelConfig> _localizedChannels =
      _channels;
  static String _fallbackTitle = 'Notification';

  static Future<void> consumePendingRoute(BuildContext context) async {
    isAppReady = true;
    isColdStart = false;

    final route = pendingRoute;
    if (route == null || route.isEmpty) return;
    pendingRoute = null;
    if (route == '/admin') return;

    final contextToUse = rootNavigatorKey.currentContext ?? context;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!contextToUse.mounted) return;
      GoRouter.of(contextToUse).push(route);
    });
  }

  /// Predefined notification channels
  static const Map<NotificationType, NotificationChannelConfig> _channels = {
    NotificationType.general: NotificationChannelConfig(
      id: 'general_channel',
      name: 'General notifications',
      description: 'General app notifications',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
    NotificationType.feePayment: NotificationChannelConfig(
      id: 'fee_payment_channel',
      name: 'Fee payment',
      description: 'Fee payment notifications and reminders',
      importance: Importance.high,
      priority: Priority.high,
    ),
    NotificationType.attendance: NotificationChannelConfig(
      id: 'attendance_channel',
      name: 'Attendance',
      description: 'Attendance notifications',
      importance: Importance.high,
      priority: Priority.high,
    ),
    NotificationType.result: NotificationChannelConfig(
      id: 'result_channel',
      name: 'Results',
      description: 'Exam results and grades',
      importance: Importance.high,
      priority: Priority.high,
    ),
    NotificationType.announcement: NotificationChannelConfig(
      id: 'announcement_channel',
      name: 'Announcements',
      description: 'Announcements',
      importance: Importance.high,
      priority: Priority.high,
    ),
    NotificationType.reminder: NotificationChannelConfig(
      id: 'reminder_channel',
      name: 'Reminders',
      description: 'Reminders',
      importance: Importance.high,
      priority: Priority.high,
    ),
    NotificationType.system: NotificationChannelConfig(
      id: 'system_channel',
      name: 'System notifications',
      description: 'App updates and system messages',
      importance: Importance.low,
      priority: Priority.low,
    ),
  };

  /// Initialize notifications with callback
  static Future<void> init({
    Function(NotificationPayload)? onNotificationTap,
  }) async {
    _onNotificationTap = onNotificationTap;

    // Set background message handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Initialize local notifications
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('ic_stat_notification');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    // Create all notification channels at startup
    await _createNotificationChannels();

    // Persist token refreshes and register the newest token where supported
    _startTokenRefreshListener();

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification opened from background/terminated state
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationOpen);

    // Check for initial notification (when app opened from terminated state)
    try {
      RemoteMessage? initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        isNotificationLaunch = true;
        _handleNotificationOpen(initialMessage);
      }
    } catch (e) {
      print('⚠️ Failed to get initial message: $e');
    }

    // Cache the current token so the next login can send it
    await getDeviceToken();
  }

  /// Request notification permission
  static Future<void> requestPermission() async {
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    print('✅ Notification permission: ${settings.authorizationStatus}');
  }

  /// Recreate Android channels after the app language changes.
  static Future<void> refreshChannels() => _createNotificationChannels();

  static Future<void> _loadLocalizedChannels() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('selected_language') ?? 'bn';
    final l10n = AppLocalizations(Locale(languageCode));
    _fallbackTitle = l10n.translate('notif_fallback_title');
    _localizedChannels = {
      for (final entry in _channels.entries)
        entry.key: _localizeChannel(entry.value, l10n),
    };
  }

  static NotificationChannelConfig _localizeChannel(
    NotificationChannelConfig config,
    AppLocalizations l10n,
  ) {
    const keys = <String, (String, String)>{
      'general_channel': ('notif_ch_general_name', 'notif_ch_general_desc'),
      'fee_payment_channel': ('notif_ch_fee_name', 'notif_ch_fee_desc'),
      'attendance_channel': ('notif_ch_att_name', 'notif_ch_att_desc'),
      'result_channel': ('notif_ch_result_name', 'notif_ch_result_desc'),
      'announcement_channel': ('notif_ch_ann_name', 'notif_ch_ann_desc'),
      'reminder_channel': ('notif_ch_rem_name', 'notif_ch_rem_desc'),
      'system_channel': ('notif_ch_sys_name', 'notif_ch_sys_desc'),
    };
    final pair = keys[config.id];
    if (pair == null) return config;
    return NotificationChannelConfig(
      id: config.id,
      name: l10n.translate(pair.$1),
      description: l10n.translate(pair.$2),
      importance: config.importance,
      priority: config.priority,
      playSound: config.playSound,
      enableVibration: config.enableVibration,
      sound: config.sound,
    );
  }

  /// Create all notification channels
  static Future<void> _createNotificationChannels() async {
    await _loadLocalizedChannels();
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin == null) return;

    for (var entry in _localizedChannels.entries) {
      final config = entry.value;
      final channel = AndroidNotificationChannel(
        config.id,
        config.name,
        description: config.description,
        importance: config.importance,
        playSound: config.playSound,
        enableVibration: config.enableVibration,
        sound: config.sound != null
            ? RawResourceAndroidNotificationSound(config.sound!)
            : null,
      );

      await androidPlugin.createNotificationChannel(channel);
      print('📢 Created channel: ${config.name}');
    }
  }

  static void _handleForegroundMessage(RemoteMessage message) async {
    print('📨 Foreground message received');
    print('   Message ID: ${message.messageId}');
    print('   Data: ${message.data}');

    if (message.notification == null && message.data.isEmpty) return;

    final title = message.notification?.title ?? message.data['title'] ?? '';
    final body = message.notification?.body ?? message.data['body'] ?? '';
    final uniqueId = '${message.messageId}_${title}_$body';

    if (_shownNotificationIds.contains(uniqueId)) {
      print('⚠️ Duplicate notification detected: $uniqueId');
      return;
    }

    _shownNotificationIds.add(uniqueId);
    Future.delayed(const Duration(seconds: 10), () {
      _shownNotificationIds.remove(uniqueId);
    });

    await _showNotificationFromRemote(message);

    final context = rootNavigatorKey.currentContext;
    if (context != null) {
      context.read<NotificationProvider>().fetchUnreadCount();

      final notifType = message.data['type'] as String?;

      // ✅ Refresh conversations for new message (Realtime Sync)
      if (notifType == 'new_message') {
        try {
          final conversationsProvider = context.read<ConversationsProvider>();
          final userIdStr = await TokenStorage.getUserId();
          final userId = userIdStr != null ? int.tryParse(userIdStr) : null;
          if (userId != null) {
            print('💬 Syncing conversations for new message (Foreground)...');
            conversationsProvider.fetchConversations(userId);
          }
        } catch (e) {
          print('⚠️ Error syncing conversations in foreground: $e');
        }
      }
    }
  }

  /// Handle notification opened (background / terminated)
  static Future<void> _handleNotificationOpen(RemoteMessage message) async {
    final route = message.data['route'] as String?;
    final Map<String, dynamic> data = Map<String, dynamic>.from(message.data);
    data.remove('route');

    final role = await TokenStorage.getUserRole();
    final payload = NotificationPayload(
      route: route ?? resolveRoute(NotificationPayload(data: data), role: role),
      data: data,
    );

    // Cold start: the router is not mounted yet. Remember the destination and
    // let the splash screen navigate once the app is ready.
    final context = rootNavigatorKey.currentContext;
    if (!isAppReady || context == null) {
      isNotificationLaunch = true;
      pendingRoute = payload.route;
      return;
    }

    try {
      context.read<NotificationProvider>().fetchUnreadCount();
    } catch (_) {}

    if (AppFeatures.chatEnabled && message.data['type'] == 'new_message') {
      try {
        final conversationsProvider = context.read<ConversationsProvider>();
        final userIdStr = await TokenStorage.getUserId();
        final userId = userIdStr != null ? int.tryParse(userIdStr) : null;
        if (userId != null) {
          conversationsProvider.fetchConversations(userId);
        }
      } catch (_) {}
    }

    _onNotificationTap?.call(payload);
  }

  /// Handle local notification tap
  static void _onNotificationResponse(NotificationResponse response) {
    if (response.payload != null) {
      final payload = NotificationPayload.fromJson(response.payload!);
      print('🔔 Local notification tapped: ${payload.toJson()}');
      _onNotificationTap?.call(payload);
    }
  }

  /// Display notification from remote (only for foreground)
  static Future<void> _showNotificationFromRemote(RemoteMessage message) async {
    await _loadLocalizedChannels();
    final title =
        message.notification?.title ?? message.data['title'] ?? _fallbackTitle;
    final body = message.notification?.body ?? message.data['body'] ?? '';

    final route = message.data['route'] as String?;
    final Map<String, dynamic> data = Map<String, dynamic>.from(message.data);
    data.remove('route');

    final role = await TokenStorage.getUserRole();
    final payload = NotificationPayload(
      route: route ?? resolveRoute(NotificationPayload(data: data), role: role),
      data: data,
    );
    final channel = _channelForMessage(message);

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final androidDetails = AndroidNotificationDetails(
      channel.id,
      channel.name,
      channelDescription: channel.description,
      icon: 'ic_stat_notification',
      color: AppColors.primaryGreen,
      importance: channel.importance,
      priority: channel.priority,
      playSound: channel.playSound,
      enableVibration: channel.enableVibration,
      styleInformation: BigTextStyleInformation(body, contentTitle: title),
    );

    // Generate consistent ID from messageId
    final notificationId =
        message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch;

    await _localNotifications.show(
      notificationId,
      title,
      body,
      NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: payload.toJson(),
    );

    debugPrint('Foreground notification displayed: $title');
  }

  static NotificationChannelConfig _channelForMessage(RemoteMessage message) {
    final raw =
        (message.data['type'] ??
                message.data['notification_type'] ??
                message.data['category'] ??
                '')
            .toString()
            .toLowerCase();

    if (raw.contains('fee')) {
      return _localizedChannels[NotificationType.feePayment]!;
    }
    if (raw.contains('attendance')) {
      return _localizedChannels[NotificationType.attendance]!;
    }
    if (raw.contains('result') || raw.contains('exam')) {
      return _localizedChannels[NotificationType.result]!;
    }
    if (raw.contains('announcement')) {
      return _localizedChannels[NotificationType.announcement]!;
    }
    if (raw.contains('reminder')) {
      return _localizedChannels[NotificationType.reminder]!;
    }
    if (raw.contains('system')) {
      return _localizedChannels[NotificationType.system]!;
    }
    return _localizedChannels[NotificationType.general]!;
  }

  /// Send local notification with specific type
  static Future<void> showNotification({
    required String title,
    required String body,
    NotificationType type = NotificationType.general,
    String? route,
    Map<String, dynamic>? data,
    int? id,
  }) async {
    await _loadLocalizedChannels();
    final config = _localizedChannels[type]!;

    final androidDetails = AndroidNotificationDetails(
      config.id,
      config.name,
      channelDescription: config.description,
      icon: 'ic_stat_notification',
      color: AppColors.primaryGreen,
      importance: config.importance,
      priority: config.priority,
      playSound: config.playSound,
      enableVibration: config.enableVibration,
      styleInformation: BigTextStyleInformation(
        body,
        contentTitle: title,
        summaryText: null,
        htmlFormatBigText: true,
        htmlFormatContentTitle: true,
        htmlFormatSummaryText: false,
        htmlFormatContent: false,
        htmlFormatTitle: false,
      ),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final payload = NotificationPayload(route: route, data: data);

    await _localNotifications.show(
      id ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      platformDetails,
      payload: payload.toJson(),
    );
  }

  /// Cancel a notification
  static Future<void> cancelNotification(int id) async {
    await _localNotifications.cancel(id);
  }

  /// Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  /// Get device FCM token, caching the newest value for the next login.
  static Future<String?> getDeviceToken() async {
    try {
      final token = await _messaging.getToken();
      if (token != null && token.trim().isNotEmpty) {
        await TokenStorage.saveFcmToken(token);
        return token;
      }
    } catch (e) {
      debugPrint('Failed to get FCM token: $e');
    }
    return TokenStorage.getFcmToken();
  }

  static void _startTokenRefreshListener() {
    if (_tokenRefreshSubscription != null) return;
    try {
      _tokenRefreshSubscription = _messaging.onTokenRefresh.listen((
        token,
      ) async {
        if (token.trim().isEmpty) return;
        await TokenStorage.saveFcmToken(token);

        final role = await TokenStorage.getUserRole();
        if (role == null) return;
        await registerRefreshedToken(role, token);
      });
    } catch (e) {
      debugPrint('Failed to listen for FCM token refresh: $e');
    }
  }

  /// Registers a refreshed FCM token for the currently signed-in role.
  static Future<void> registerRefreshedToken(
    UserRole role,
    String token,
  ) async {
    try {
      switch (role) {
        case UserRole.admin:
          await AdminAuthService().registerDeviceToken(token);
        case UserRole.teacher:
          await AuthService().registerTeacherDeviceToken(token);
        case UserRole.parent:
          await AuthService().registerParentDeviceToken(token);
      }
    } catch (e) {
      debugPrint('Failed to register refreshed ${role.name} device token: $e');
    }
  }

  /// Resolves the screen to open from a push notification payload.
  ///
  /// The backend sends `data.type` (and no `route`), so the screen is chosen
  /// from the type. A `route` value is still honored when present.
  static String resolveRoute(NotificationPayload payload, {UserRole? role}) {
    final explicitRoute = payload.route?.trim();
    if (explicitRoute != null && explicitRoute.isNotEmpty) {
      final normalized = explicitRoute.startsWith('/')
          ? explicitRoute
          : '/$explicitRoute';
      if (!AppFeatures.chatEnabled &&
          (normalized.startsWith('/conversations') ||
              normalized.startsWith('/chat'))) {
        return '/notifications';
      }
      if (role == UserRole.admin && !normalized.startsWith('/admin')) {
        return '/admin';
      }
      return normalized;
    }

    final data = payload.data ?? const <String, dynamic>{};
    final type = (data['type'] ?? data['notification_type'] ?? '')
        .toString()
        .toLowerCase();

    if (role == UserRole.admin) return '/admin';
    if (type == 'new_message' ||
        type.contains('chat') ||
        type.contains('message')) {
      return AppFeatures.chatEnabled ? '/conversations' : '/notifications';
    }
    if (type.contains('fee') ||
        type.contains('attendance') ||
        type.contains('result') ||
        type.contains('exam')) {
      if (role != UserRole.parent) return '/notifications';
      if (type.contains('fee')) return '/fees';
      if (type.contains('attendance')) return '/attendance';
      return '/results';
    }
    if (type.contains('diary') || type.contains('homework')) {
      return role == UserRole.teacher ? '/teacher/diaries' : '/parent/diaries';
    }
    if (type.contains('progress')) {
      return role == UserRole.teacher
          ? '/teacher/progress'
          : '/parent/progress';
    }
    return '/notifications';
  }

  /// Subscribe to topic
  static Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
    print('📡 Subscribed to topic: $topic');
  }

  /// Unsubscribe from topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
    print('📡 Unsubscribed from topic: $topic');
  }

  /// Update FCM token on server
  static Future<void> updateTokenOnServer(
    Future<void> Function(String token) updateFunction,
  ) async {
    final token = await getDeviceToken();
    if (token != null) {
      print('🟩 [Token] Sending initial token to backend...');
      await updateFunction(token);
    }

    // Listen for token refresh
    _messaging.onTokenRefresh.listen((newToken) async {
      print('🔄 Token refreshed: $newToken');
      await updateFunction(newToken);
      print('✅ [Token] Updated on backend successfully.');
    });
  }

  /// Get pending notifications count
  static Future<int> getPendingNotificationCount() async {
    final pending = await _localNotifications.pendingNotificationRequests();
    return pending.length;
  }

  /// Check if notifications are enabled
  static Future<bool> areNotificationsEnabled() async {
    final settings = await _messaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }
}
