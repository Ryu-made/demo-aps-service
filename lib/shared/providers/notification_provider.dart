import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_provider.g.dart';

@riverpod
class NotificationNotifier extends _$NotificationNotifier {
  @override
  List<String> build() => [];

  void addNotification(String message) {
    state = [...state, message];
  }

  void clearNotifications() {
    state = [];
  }
}
