// lib/core/services/background_service.dart
import 'package:flutter/foundation.dart';

/// BackgroundService (DISABLED)
/// الهدف: منع أي استهلاك للـ API والتطبيق مغلق.
/// - لا WorkManager
/// - لا مهام دورية
/// - لا فحص تغيّر أسعار
///
/// مهم: تركنا نفس أسماء الدوال عشان باقي المشروع ما ينكسر.
class BackgroundService {
  BackgroundService._();
  static final BackgroundService instance = BackgroundService._();

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;
    debugPrint('ℹ️ BackgroundService initialized (DISABLED)');
  }

  // كانت ترسل إشعارات محلية في الخلفية — الآن معطّلة
  Future<void> sendLocalNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    debugPrint('ℹ️ sendLocalNotification skipped (Background disabled)');
  }

  // ─── Schedule periodic tasks (DISABLED) ──────────────────────────────────
  Future<void> scheduleRatesRefresh({Duration? frequency}) async {
    debugPrint('ℹ️ scheduleRatesRefresh skipped (Background disabled)');
  }

  Future<void> scheduleGoldRefresh({Duration? frequency}) async {
    debugPrint('ℹ️ scheduleGoldRefresh skipped (Background disabled)');
  }

  Future<void> scheduleAlertsCheck({Duration? frequency}) async {
    debugPrint('ℹ️ scheduleAlertsCheck skipped (Background disabled)');
  }

  // ─── Cancel tasks (DISABLED) ─────────────────────────────────────────────
  Future<void> cancelAllTasks() async {
    debugPrint('ℹ️ cancelAllTasks skipped (Background disabled)');
  }

  Future<void> cancelTask(String taskName) async {
    debugPrint('ℹ️ cancelTask($taskName) skipped (Background disabled)');
  }

  // ─── One-off task (DISABLED) ─────────────────────────────────────────────
  Future<void> runOneTimeTask(String taskName, {Map<String, dynamic>? data}) async {
    debugPrint('ℹ️ runOneTimeTask($taskName) skipped (Background disabled)');
  }
}