import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class FcmService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initFcm({required String backendUrl, String? jwtToken}) async {
    // Inicializar flutter_local_notifications
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'fcm_channel',
      'Notificaciones FCM',
      description: 'Canal para notificaciones FCM',
      importance: Importance.high,
    );
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
    await Firebase.initializeApp();
    String? token = await FirebaseMessaging.instance.getToken();
    print('FCM Token: ' + (token ?? 'No disponible'));

    // Enviar el token al backend
    if (token != null) {
      final url = Uri.parse(backendUrl);
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (jwtToken != null) 'Authorization': 'Bearer $jwtToken',
        },
        body: jsonEncode({
          'token_fcm': token,
          'mensaje': '¡Tienes expensas vencidas! Por favor realiza el pago.',
        }),
      );
      print('Respuesta backend: ${response.body}');
    }

    // Listener para recibir notificaciones push
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      print('🟢 [FCM] Notificación recibida en primer plano');
      print('🟢 [FCM] Título: ${message.notification?.title ?? 'Sin título'}');
      print('🟢 [FCM] Cuerpo: ${message.notification?.body ?? 'Sin cuerpo'}');
      print('🟢 [FCM] Datos: ${message.data}');

      // Mostrar notificación local con flutter_local_notifications
      await flutterLocalNotificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch.remainder(100000),
        message.notification?.title ?? 'Notificación',
        message.notification?.body ?? '',
        NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
      );
    });
  }
}
