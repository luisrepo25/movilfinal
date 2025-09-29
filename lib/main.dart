import 'package:app_condominio/login/login.dart';
import 'package:app_condominio/navigation/nav.dart';
import 'package:flutter/material.dart';
import 'services/fcm_service.dart';
import 'services/fcm_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_condominio/screen/seguridad_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FcmService().initFcm(
    backendUrl:
        'http://192.168.0.11:8000/api/expensas/enviar-alerta-expensa-vencida/',
    jwtToken: null, // Si tienes un JWT, colócalo aquí
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  /// Revisa si existe un token guardado y retorna el rol si existe
  Future<String?> _getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token == null || token.isEmpty) return null;
    return prefs.getString('primary_role');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Administración Condominio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      routes: {
        '/login': (context) => const SignInPage1(),
        '/navbar': (context) => const NavegacionInferiorSimple(),
        '/seguridad-dashboard': (context) => const SeguridadDashboardScreen(),
      },
      // Aquí decidimos qué pantalla mostrar
      home: FutureBuilder<String?>(
        future: _getUserRole(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          // Mostrar el valor leído de primary_role para depuración
          final role = snapshot.data;
          print('[MAIN] Valor leído de primary_role: "$role"');
          if (role == 'Seguridad') {
            return const SeguridadDashboardScreen();
          } else if (role != null && role.isNotEmpty) {
            return const NavegacionInferiorSimple();
          } else {
            return const SignInPage1();
          }
        },
      ),
    );
  }
}
