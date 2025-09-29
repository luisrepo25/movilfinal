import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'seguridad_lista_screen.dart';
import 'visitas_dia_screen.dart';

class SeguridadDashboardScreen extends StatefulWidget {
  const SeguridadDashboardScreen({super.key});

  @override
  State<SeguridadDashboardScreen> createState() =>
      _SeguridadDashboardScreenState();
}

class _SeguridadDashboardScreenState extends State<SeguridadDashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const SeguridadListaScreen(),
    const VisitasDiaScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF16181C), // gris oscuro
        cardColor: const Color(0xFF23262B), // gris más claro
        drawerTheme: const DrawerThemeData(backgroundColor: Color(0xFF23262B)),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF22242A), // azul grisáceo oscuro
          elevation: 4,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
          bodyLarge: TextStyle(color: Colors.white),
          titleLarge: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.blueGrey),
        colorScheme: ColorScheme.dark(
          primary: Colors.blueGrey,
          secondary: Colors.grey,
        ),
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Dashboard Seguridad')),
        drawer: Drawer(
          child: Column(
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(color: Color(0xFF22242A)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(Icons.security, size: 48, color: Colors.blueGrey),
                    SizedBox(height: 8),
                    Text(
                      'Panel Seguridad',
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.list),
                title: const Text('Lista de personas'),
                selected: _selectedIndex == 0,
                selectedTileColor: Color(0xFF23243A),
                onTap: () {
                  setState(() {
                    _selectedIndex = 0;
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.today),
                title: const Text('Visitas del día'),
                selected: _selectedIndex == 1,
                selectedTileColor: Color(0xFF23243A),
                onTap: () {
                  setState(() {
                    _selectedIndex = 1;
                  });
                  Navigator.pop(context);
                },
              ),
              const Spacer(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text(
                  'Cerrar sesión',
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.remove('access_token');
                  await prefs.remove('primary_role');
                  await prefs.remove('roles');
                  if (!mounted) return;
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil('/login', (route) => false);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        body: _pages[_selectedIndex],
      ),
    );
  }
}
