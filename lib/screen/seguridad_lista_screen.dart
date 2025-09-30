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
  List<dynamic> usuarios = [];
  bool loading = true;
  String errorMsg = '';
  String search = '';

  @override
  void initState() {
    super.initState();
    fetchPropietariosInquilinos();
  }

  Future<void> fetchPropietariosInquilinos() async {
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
        'http://192.168.0.11:8000/api/seguridad/lista-propietarios-inquilinos/',
      );
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      debugPrint('[SEGURIDAD] Status code: ${response.statusCode}');
      debugPrint('[SEGURIDAD] Body recibido: ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('[SEGURIDAD] Decodificado: $data');
        if (data['data'] is List) {
          setState(() {
            usuarios = data['data'];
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

  List<dynamic> get filteredUsuarios {
    if (search.isEmpty) return usuarios;
    return usuarios.where((u) {
      final nombre = (u['nombres_completos'] ?? '').toString().toLowerCase();
      final documento = (u['documento_identidad'] ?? '')
          .toString()
          .toLowerCase();
      final unidad = (u['unidad_residencial'] ?? '').toString().toLowerCase();
      final tipo = (u['tipo_residente'] ?? '').toString().toLowerCase();
      return nombre.contains(search) ||
          documento.contains(search) ||
          unidad.contains(search) ||
          tipo.contains(search);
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
                labelText: 'Buscar por nombre, documento, unidad o tipo',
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
                child: filteredUsuarios.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay propietarios o inquilinos.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredUsuarios.length,
                        itemBuilder: (context, index) {
                          final usuario = filteredUsuarios[index];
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
                            child: ListTile(
                              leading: usuario['foto_perfil_url'] != null
                                  ? CircleAvatar(
                                      backgroundImage: NetworkImage(
                                        usuario['foto_perfil_url'],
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
                                usuario['nombres_completos'] ?? '',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Documento: ${usuario['documento_identidad'] ?? ''}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  Text(
                                    'Unidad: ${usuario['unidad_residencial'] ?? ''}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  Text(
                                    'Tipo: ${usuario['tipo_residente'] ?? ''}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  Text(
                                    'Email: ${usuario['email'] ?? ''}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  Text(
                                    'Teléfono: ${usuario['telefono'] ?? ''}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  Text(
                                    'Activo: ${usuario['activo'] == true ? "Sí" : "No"}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  if (usuario['fecha_creacion'] != null)
                                    Text(
                                      'Fecha creación: ${usuario['fecha_creacion']}',
                                      style: const TextStyle(
                                        color: Colors.white70,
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
