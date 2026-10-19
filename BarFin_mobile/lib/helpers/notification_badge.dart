import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationBadge {
  NotificationBadge._();

  static final ValueNotifier<bool> hasUnread = ValueNotifier<bool>(false);

  static Future<void> markAsRead([String? announcementId]) async {
    hasUnread.value = false;
    if (announcementId != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_seen_announcement_id', announcementId);
    }
  }

  static void markAsUnread() {
    hasUnread.value = true;
  }

  static Future<void> checkUnread(String? latestAnnouncementId) async {
    if (latestAnnouncementId == null || latestAnnouncementId.isEmpty) {
      hasUnread.value = false;
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final lastSeenId = prefs.getString('last_seen_announcement_id');
    hasUnread.value = latestAnnouncementId != lastSeenId;
  }
}
