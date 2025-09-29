import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class VisitasDiaScreen extends StatefulWidget {
  const VisitasDiaScreen({super.key});

  @override
  State<VisitasDiaScreen> createState() => _VisitasDiaScreenState();
}

class _VisitasDiaScreenState extends State<VisitasDiaScreen> {
  List<dynamic> visitas = [];
  bool loading = true;
  String errorMsg = '';
  String search = '';

  @override
  void initState() {
    super.initState();
    fetchVisitas();
  }

  Future<void> fetchVisitas() async {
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
        debugPrint('[VISITAS] No hay token de autenticación.');
        return;
      }
      final url = Uri.parse(
        'http://192.168.0.11:8000/api/visitas/del-dia-seguridad/',
      );
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      debugPrint('[VISITAS] Status code: ${response.statusCode}');
      debugPrint('[VISITAS] Body recibido: ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('[VISITAS] Decodificado: $data');
        setState(() {
          visitas = data;
          loading = false;
          errorMsg = '';
        });
      } else {
        final data = jsonDecode(response.body);
        setState(() {
          errorMsg =
              (data['detail'] ?? 'Error al obtener visitas.') +
              '\n${response.body}';
          loading = false;
        });
        debugPrint('[VISITAS] Error: ${data['detail'] ?? response.body}');
      }
    } catch (e) {
      setState(() {
        errorMsg = 'Error de conexión: $e';
        loading = false;
      });
      debugPrint('[VISITAS] Error de conexión: $e');
    }
  }

  List<dynamic> get filteredVisitas {
    if (search.isEmpty) return visitas;
    return visitas.where((v) {
      final nombre = (v['nombre_visitante'] ?? '').toString().toLowerCase();
      final doc = (v['documento_visitante'] ?? '').toString().toLowerCase();
      final estado = (v['estado'] ?? '').toString().toLowerCase();
      final motivo = (v['motivo_visita'] ?? '').toString().toLowerCase();
      final hora = (v['fecha_hora_programada'] ?? '').toString().toLowerCase();
      return nombre.contains(search) ||
          doc.contains(search) ||
          estado.contains(search) ||
          motivo.contains(search) ||
          hora.contains(search);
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
            Row(
              children: [
                Expanded(
                  child: TextField(
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Buscar visitante, documento o estado',
                      labelStyle: const TextStyle(color: Colors.blueGrey),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Colors.blueGrey,
                      ),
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
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.blueGrey),
                  onPressed: fetchVisitas,
                  tooltip: 'Refrescar',
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (loading)
              const Center(
                child: CircularProgressIndicator(color: Colors.blueGrey),
              ),
            if (errorMsg.isNotEmpty)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.redAccent,
                      size: 40,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      errorMsg,
                      style: const TextStyle(color: Colors.redAccent),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            if (!loading && errorMsg.isEmpty)
              Expanded(
                child: filteredVisitas.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay visitas programadas para hoy.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredVisitas.length,
                        itemBuilder: (context, index) {
                          final visita = filteredVisitas[index];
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
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                                vertical: 12.0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const CircleAvatar(
                                        backgroundColor: Colors.blueGrey,
                                        child: Icon(
                                          Icons.person_pin,
                                          color: Colors.white,
                                        ),
                                        radius: 22,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          visita['nombre_visitante'] ?? '',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.blueGrey,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          visita['estado'] ?? '',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.badge,
                                        color: Colors.grey,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Documento: ${visita['documento_visitante'] ?? ''}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.info_outline,
                                        color: Colors.blueGrey,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Motivo: ${visita['motivo_visita'] ?? ''}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time,
                                        color: Colors.grey,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Hora: ${visita['fecha_hora_programada'] ?? ''}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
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
