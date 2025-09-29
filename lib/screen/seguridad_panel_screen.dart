import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SeguridadPanelScreen extends StatefulWidget {
  const SeguridadPanelScreen({super.key});

  @override
  State<SeguridadPanelScreen> createState() => _SeguridadPanelScreenState();
}

class _SeguridadPanelScreenState extends State<SeguridadPanelScreen> {
  List<dynamic> personas = [];
  bool loading = true;
  String errorMsg = '';
  String search = '';

  @override
  void initState() {
    super.initState();
    fetchPersonas();
  }

  Future<void> fetchPersonas() async {
    setState(() {
      loading = true;
      errorMsg = '';
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null || token.isEmpty) {
        setState(() {
          errorMsg = 'No hay token de autenticación.';
          loading = false;
        });
        return;
      }
      final url = Uri.parse(
        'http://192.168.0.11:8000/api/authz/acceso/listar/',
      );
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      debugPrint('[SEGURIDAD] Status code: ${response.statusCode}');
      debugPrint('[SEGURIDAD] Body recibido: ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('[SEGURIDAD] Decodificado: $data');
        if (data['success'] == true && data['data'] is List) {
          setState(() {
            personas = data['data'];
            loading = false;
            errorMsg = '';
          });
        } else {
          setState(() {
            errorMsg = 'Respuesta inesperada del servidor.\n$data';
            loading = false;
          });
        }
      } else {
        final data = jsonDecode(response.body);
        setState(() {
          errorMsg =
              (data['message'] ?? 'Error al obtener datos.') +
              '\n${response.body}';
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMsg = 'Error de conexión: $e';
        loading = false;
      });
    }
  }

  List<dynamic> get filteredPersonas {
    if (search.isEmpty) return personas;
    return personas.where((p) {
      final nombre = (p['nombre_completo'] ?? '').toString().toLowerCase();
      final tipo = (p['tipo_persona'] ?? '').toString().toLowerCase();
      final doc = (p['documento_identidad'] ?? '').toString().toLowerCase();
      return nombre.contains(search) ||
          tipo.contains(search) ||
          doc.contains(search);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Seguridad'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
            onPressed: fetchPersonas,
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar por nombre, tipo o documento',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  search = value.toLowerCase();
                });
              },
            ),
            const SizedBox(height: 16),
            if (loading) const Center(child: CircularProgressIndicator()),
            if (errorMsg.isNotEmpty)
              Center(
                child: Text(
                  errorMsg,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            if (!loading && errorMsg.isEmpty)
              Expanded(
                child: filteredPersonas.isEmpty
                    ? const Center(child: Text('No hay personas registradas.'))
                    : ListView.builder(
                        itemCount: filteredPersonas.length,
                        itemBuilder: (context, index) {
                          final persona = filteredPersonas[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ExpansionTile(
                              leading: persona['foto_perfil'] != null
                                  ? CircleAvatar(
                                      backgroundImage: NetworkImage(
                                        persona['foto_perfil'],
                                      ),
                                    )
                                  : const CircleAvatar(
                                      child: Icon(Icons.person),
                                    ),
                              title: Text(persona['nombre_completo'] ?? ''),
                              subtitle: Text(
                                '${persona['tipo_persona'] ?? ''} • ${persona['documento_identidad'] ?? ''}',
                              ),
                              trailing: Text(persona['edad']?.toString() ?? ''),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0,
                                    vertical: 8.0,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (persona['telefono'] != null)
                                        Text(
                                          'Teléfono: ${persona['telefono']}',
                                        ),
                                      if (persona['email'] != null)
                                        Text('Email: ${persona['email']}'),
                                      if (persona['fecha_nacimiento'] != null)
                                        Text(
                                          'Fecha de nacimiento: ${persona['fecha_nacimiento']}',
                                        ),
                                      if (persona['pais'] != null)
                                        Text('País: ${persona['pais']}'),
                                      if (persona['direccion'] != null)
                                        Text(
                                          'Dirección: ${persona['direccion']}',
                                        ),
                                      if (persona['activo'] != null)
                                        Text(
                                          'Activo: ${persona['activo'] ? "Sí" : "No"}',
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
