import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ── Background handler ──
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await FCMService.instance.showLocalNotification(message);
}

class FCMService {
  // Singleton pattern constructor
  FCMService._internal();
  static final FCMService instance = FCMService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  final AndroidNotificationChannel _channel = const AndroidNotificationChannel(
    'chat_channel',
    'Chat Notifications',
    description: 'New message notifications',
    importance: Importance.high,
  );

  // ── Initialize ──
  Future<void> init() async {
    // 1. Permission request
    await _fcm.requestPermission(alert: true, badge: true, sound: true);

    // 2. Android settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // 3. Initialize with required callback (Error Fixed Here)
    await _localNotifications.initialize(
      settings: const InitializationSettings(android: androidSettings),
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        // Jab user notification pe click karega tab ye run hoga
        print("Notification tapped: ${details.payload}");
      },
    );

    // 4. Android channel create
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    // 5. Background handler register
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // 6. Foreground notification listener
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      showLocalNotification(message);
    });

    // 7. Token refresh listener
    _fcm.onTokenRefresh.listen((newToken) {
      _saveToken(newToken);
    });

    // 8. Auth state listener (Jab bhi user login hoga, token save ho jayega)
    FirebaseAuth.instance.authStateChanges().listen((User? user) async {
      if (user != null) {
        final token = await _fcm.getToken();
        if (token != null) {
          await _saveToken(token);
        }
      }
    });
  }

  // ── Token Firestore mein save ──
  Future<void> saveTokenToFirestore() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final token = await _fcm.getToken();
    if (token != null) {
      await _saveToken(token);
    }
  }

  Future<void> _saveToken(String token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    // .update() ki jagah .set(merge: true) use kiya hai taake agar user doc na ho to crash na ho
    await FirebaseFirestore.instance.collection('Users').doc(uid).set({
      'fcmToken': token,
    }, SetOptions(merge: true));
  }

  // ── Local notification show ──
  Future<void> showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    await _localNotifications.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  // ── Doosre user ka token lo ──
  Future<String?> getUserToken(String uid) async {
    final doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(uid)
        .get();
    return doc.data()?['fcmToken'];
  }
}
