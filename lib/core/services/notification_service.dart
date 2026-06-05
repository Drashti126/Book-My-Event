import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';

class InAppNotification {
  final String title;
  final String message;
  final IconData icon;
  final Color color;

  InAppNotification({
    required this.title,
    required this.message,
    required this.icon,
    required this.color,
  });
}

class NotificationNotifier extends StateNotifier<InAppNotification?> {
  NotificationNotifier() : super(null);

  void showNotification({
    required String title,
    required String message,
    IconData icon = Icons.notifications_active_rounded,
    Color color = AppColors.primaryCyan,
  }) {
    state = InAppNotification(
      title: title,
      message: message,
      icon: icon,
      color: color,
    );

    // Automatically slide dismiss after 4 seconds
    Future.delayed(const Duration(seconds: 4), () {
      if (state?.title == title) {
        state = null;
      }
    });
  }

  void dismiss() {
    state = null;
  }
}

final notificationProvider = StateNotifierProvider<NotificationNotifier, InAppNotification?>((ref) {
  return NotificationNotifier();
});
