import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/book_model.dart';

/// Quản lý quyền, trạng thái bật/tắt và hiển thị thông báo cục bộ.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const _prefKey = 'notifications_enabled';
  static const _channelId = 'bookstore_orders';
  static const _channelName = 'Đơn hàng Góc Sách';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _enabled = true;
  int _nextId = 1;

  bool get enabled => _enabled;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _enabled = prefs.getBool(_prefKey) ?? true;
    } catch (_) {}

    if (kIsWeb || _initialized) return;
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {
      // Môi trường test hoặc nền tảng chưa hỗ trợ plugin thông báo.
    }
  }

  /// Trả về trạng thái thực tế sau khi lưu và xin quyền (Android 13+).
  Future<bool> setEnabled(bool value) async {
    if (value && _initialized && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final granted = await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
        if (granted == false) {
          _enabled = false;
          await _savePreference(false);
          return false;
        }
      } catch (_) {}
    }

    _enabled = value;
    await _savePreference(value);

    if (value) {
      await show(
        title: 'Đã bật thông báo',
        body: 'Bạn sẽ nhận cập nhật khi đặt hàng thành công tại Góc Sách.',
      );
    }
    return value;
  }

  Future<void> showOrderSuccess(int totalAmount) => show(
        title: 'Đặt hàng thành công',
        body: 'Đơn hàng ${formatVnd(totalAmount)} của bạn đã được ghi nhận.',
      );

  Future<void> show({required String title, required String body}) async {
    if (!_enabled || !_initialized) return;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Thông báo trạng thái đơn hàng từ Góc Sách',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    try {
      await _plugin.show(
        id: _nextId++,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (_) {}
  }

  Future<void> _savePreference(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, value);
    } catch (_) {}
  }
}
