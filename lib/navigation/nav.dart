import 'package:app_condominio/widgets/reserva.dart';
import 'package:flutter/material.dart';
import 'package:app_condominio/screen/comunicacion_screen.dart';
import 'package:app_condominio/screen/finanzas_screen.dart';
import 'package:app_condominio/screen/notificaciones_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<String?> _getPrimaryRole() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('primary_role');
}

class _NavegacionInferiorSimpleState extends State<NavegacionInferiorSimple> {
  int _indiceSeleccionado = 0;

  // Lista de vistas que vamos a mostrar según la opción seleccionada
  final List<Widget> _paginas = [
    FinanzasScreen(),
    ComunicacionScreen(),
    ReservaScreen(), // Aquí se agrega la pantalla de Reserva
    NotificacionesScreen(),
  ];

  final BottomNavigationBarType _tipoNavInferior =
      BottomNavigationBarType.fixed;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _getPrimaryRole(),
      builder: (context, snapshot) {
        final isSeguridad = snapshot.data == 'Seguridad';
        if (isSeguridad) {
          // Mostrar solo el panel de seguridad y ocultar la barra inferior
          return Scaffold(
            appBar: AppBar(
              title: const Text('Panel de Seguridad'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  tooltip: 'Cerrar sesión',
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.remove('access_token');
                    await prefs.remove('refresh_token');
                    await prefs.remove('user');
                    await prefs.remove('roles');
                    await prefs.remove('primary_role');
                    if (!mounted) return;
                    Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil('/login', (route) => false);
                  },
                ),
              ],
            ),
            body: Builder(
              builder: (context) {
                Future.microtask(() {
                  Navigator.of(
                    context,
                  ).pushReplacementNamed('/seguridad-panel');
                });
                return const Center(child: CircularProgressIndicator());
              },
            ),
          );
        }
        // Vista normal para otros roles
        return Scaffold(
          appBar: AppBar(
            title: const Text('Administración Condominio'),
            actions: [
              if (isSeguridad)
                IconButton(
                  icon: const Icon(Icons.security),
                  tooltip: 'Panel de Seguridad',
                  onPressed: () {
                    Navigator.of(context).pushNamed('/seguridad-panel');
                  },
                ),
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Cerrar sesión',
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.remove('access_token');
                  await prefs.remove('refresh_token');
                  await prefs.remove('user');
                  await prefs.remove('roles');
                  await prefs.remove('primary_role');
                  if (!mounted) return;
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil('/login', (route) => false);
                },
              ),
            ],
          ),
          body: _paginas[_indiceSeleccionado],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _indiceSeleccionado,
            selectedItemColor: const Color(0xff6200ee),
            unselectedItemColor: const Color(0xff757575),
            type: _tipoNavInferior,
            onTap: (index) {
              setState(() {
                _indiceSeleccionado = index;
              });
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.payment_outlined),
                activeIcon: Icon(Icons.payment),
                label: 'Finanzas',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.notifications_active),
                activeIcon: Icon(Icons.notifications),
                label: 'Notificaciones',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.shopping_bag_outlined),
                activeIcon: Icon(Icons.shopping_bag),
                label: 'Reserva',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                activeIcon: Icon(Icons.person_rounded),
                label: 'Perfil',
              ),
            ],
          ),
        );
      },
    );
  }
}

class NavegacionInferiorSimple extends StatefulWidget {
  const NavegacionInferiorSimple({super.key});

  @override
  State<NavegacionInferiorSimple> createState() =>
      _NavegacionInferiorSimpleState();
}
