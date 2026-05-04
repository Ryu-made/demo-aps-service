// import 'package:flutter/foundation.dart';
// TODO: import 'package:firebase_messaging/firebase_messaging.dart';

class FcmService {
  // TODO: static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    // TODO: 알림 권한 요청
    // final settings = await _messaging.requestPermission(
    //   alert: true,
    //   badge: true,
    //   sound: true,
    // );
    // debugPrint('FCM 권한 상태: ${settings.authorizationStatus}');

    // TODO: FCM 토큰 획득 (웹은 vapidKey 필수)
    // final token = await _messaging.getToken(
    //   vapidKey: 'YOUR_VAPID_KEY',
    // );
    // debugPrint('FCM Token: $token');
    // TODO: 토큰을 백엔드 서버로 전송

    // TODO: 포그라운드 메시지 수신 핸들러
    // FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    //   debugPrint('포그라운드 메시지: ${message.notification?.title}');
    //   // TODO: ref.read(notificationProvider.notifier).addNotification(message.notification?.title ?? '')
    // });
  }
}
