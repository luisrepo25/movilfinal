import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SeguridadListaScreen extends StatefulWidget {
  const SeguridadListaScreen({super.key});

  @override
  State<SeguridadListaScreen> createState() => _SeguridadListaScreenState();
}

class _SeguridadListaScreenState extends State<SeguridadListaScreen> {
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
    return Container(
      color: const Color(0xFF16181C),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Buscar por nombre, tipo o documento',
                labelStyle: const TextStyle(color: Colors.blueGrey),
                prefixIcon: const Icon(Icons.search, color: Colors.blueGrey),
                filled: true,
                fillColor: const Color(0xFF23262B),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  search = value.toLowerCase();
                });
              },
            ),
            const SizedBox(height: 16),
            if (loading)
              const Center(
                child: CircularProgressIndicator(color: Colors.blueGrey),
              ),
            if (errorMsg.isNotEmpty)
              Center(
                child: Text(
                  errorMsg,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            if (!loading && errorMsg.isEmpty)
              Expanded(
                child: filteredPersonas.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay personas registradas.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredPersonas.length,
                        itemBuilder: (context, index) {
                          final persona = filteredPersonas[index];
                          return Card(
                            color: const Color(0xFF23262B),
                            elevation: 6,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            margin: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 4,
                            ),
                            child: Theme(
                              data: Theme.of(context).copyWith(
                                dividerColor: Colors.transparent,
                                iconTheme: const IconThemeData(
                                  color: Colors.blueGrey,
                                ),
                              ),
                              child: ExpansionTile(
                                leading: persona['foto_perfil'] != null
                                    ? CircleAvatar(
                                        backgroundImage: NetworkImage(
                                          persona['foto_perfil'],
                                        ),
                                        radius: 24,
                                      )
                                    : const CircleAvatar(
                                        backgroundColor: Colors.blueGrey,
                                        child: Icon(
                                          Icons.person,
                                          color: Colors.white,
                                        ),
                                        radius: 24,
                                      ),
                                title: Text(
                                  persona['nombre_completo'] ?? '',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                subtitle: Text(
                                  '${persona['tipo_persona'] ?? ''} • ${persona['documento_identidad'] ?? ''}',
                                  style: const TextStyle(color: Colors.white70),
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.blueGrey,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    persona['edad']?.toString() ?? '',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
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
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.phone,
                                                color: Colors.grey,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Teléfono: ${persona['telefono']}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        if (persona['email'] != null)
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.email,
                                                color: Colors.blueGrey,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Email: ${persona['email']}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        if (persona['fecha_nacimiento'] != null)
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.cake,
                                                color: Colors.grey,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Fecha de nacimiento: ${persona['fecha_nacimiento']}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        if (persona['pais'] != null)
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.flag,
                                                color: Colors.blueGrey,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'País: ${persona['pais']}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        if (persona['direccion'] != null)
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.home,
                                                color: Colors.grey,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Dirección: ${persona['direccion']}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        if (persona['activo'] != null)
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.check_circle,
                                                color: Colors.blueGrey,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Activo: ${persona['activo'] ? "Sí" : "No"}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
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
