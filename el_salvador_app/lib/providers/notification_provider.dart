import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String icon;
  final DateTime timestamp;
  final bool isRead;
  final String? placeId;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.icon = '📍',
    required this.timestamp,
    this.isRead = false,
    this.placeId,
  });

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      icon: icon,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      placeId: placeId,
    );
  }
}

class NotificationState {
  final List<AppNotification> notifications;

  const NotificationState({this.notifications = const []});

  int get unreadCount => notifications.where((n) => !n.isRead).length;
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  NotificationNotifier() : super(const NotificationState()) {
    _loadSampleNotifications();
  }

  void _loadSampleNotifications() {
    final now = DateTime.now();
    state = NotificationState(
      notifications: [
        AppNotification(
          id: 'n1',
          title: '🌋 Discover Volcán de Santa Ana',
          body: 'The highest volcano in El Salvador is just 65km away! Perfect weather for hiking today.',
          icon: '🌋',
          timestamp: now.subtract(const Duration(minutes: 30)),
          placeId: 'p1',
        ),
        AppNotification(
          id: 'n2',
          title: '🎉 Festival this weekend!',
          body: 'Flower & Palms Festival in Panchimalco is happening this weekend. Don\'t miss it!',
          icon: '🎉',
          timestamp: now.subtract(const Duration(hours: 2)),
        ),
        AppNotification(
          id: 'n3',
          title: '🏖️ New beach destination',
          body: 'Playa El Zonte was just added to your recommendations based on your interests.',
          icon: '🏖️',
          timestamp: now.subtract(const Duration(hours: 5)),
          placeId: 'p11',
        ),
        AppNotification(
          id: 'n4',
          title: '⭐ Review reminder',
          body: 'You visited Playa El Tunco recently. Share your experience with other travelers!',
          icon: '⭐',
          timestamp: now.subtract(const Duration(days: 1)),
          placeId: 'p3',
        ),
        AppNotification(
          id: 'n5',
          title: '🗺️ Itinerary update',
          body: 'Your smart itinerary for tomorrow is ready. Check it out!',
          icon: '🗺️',
          timestamp: now.subtract(const Duration(days: 1, hours: 3)),
        ),
      ],
    );
  }

  void markAsRead(String id) {
    state = NotificationState(
      notifications: state.notifications.map((n) {
        if (n.id == id) return n.copyWith(isRead: true);
        return n;
      }).toList(),
    );
  }

  void markAllAsRead() {
    state = NotificationState(
      notifications: state.notifications
          .map((n) => n.copyWith(isRead: true))
          .toList(),
    );
  }

  void addNotification(AppNotification notification) {
    state = NotificationState(
      notifications: [notification, ...state.notifications],
    );
  }

  void removeNotification(String id) {
    state = NotificationState(
      notifications: state.notifications.where((n) => n.id != id).toList(),
    );
  }
}

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  return NotificationNotifier();
});
