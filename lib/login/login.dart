import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';

final Logger _logger = Logger();

class SignInPage1 extends StatefulWidget {
  const SignInPage1({super.key});

  @override
  State<SignInPage1> createState() => _SignInPage1State();
}

class _SignInPage1State extends State<SignInPage1> {
  bool _isPasswordVisible = false;
  bool _rememberMe = false;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Función para login con backend Django
  Future<void> _login(String email, String password) async {
    const String baseUrl = "http://192.168.0.11:8000/api/authz/login/";
    _logger.d('[DEBUG] URL usada para login: $baseUrl');
    _logger.d('[DEBUG] Iniciando login para email: $email');
    try {
      _logger.d('[DEBUG] Enviando POST a $baseUrl');
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      _logger.d('[DEBUG] Status code recibido: ${response.statusCode}');
      _logger.d('[DEBUG] Body recibido (crudo): ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _logger.d(
          '[DEBUG] JSON completo recibido del backend: ${response.body}',
        );
        _logger.d('[DEBUG] Decodificando respuesta exitosa: $data');
        final token = data['access'];
        final refresh = data['refresh'];
        final user = data['user'];
        final roles = data['roles'];
        final primaryRole = data['primary_role'];
        if (token == null || refresh == null) {
          _logger.d('[DEBUG] Token de acceso o refresh nulo. Respuesta: $data');
          if (!mounted) return;
          _showError('Respuesta inválida del servidor. Intenta nuevamente.');
          return;
        }
        _logger.d('[DEBUG] Token de acceso: $token');
        _logger.d('[DEBUG] Token de refresco: $refresh');
        if (user != null) _logger.d('[DEBUG] Usuario: $user');
        if (roles != null) _logger.d('[DEBUG] Roles: $roles');
        final prefs = await SharedPreferences.getInstance();
        if (primaryRole != null) {
          _logger.d('[DEBUG] Rol principal recibido: "$primaryRole"');
          _logger.d(
            '[DEBUG] Guardando primary_role en SharedPreferences: "$primaryRole"',
          );
          await prefs.setString('primary_role', primaryRole);
        }
        await prefs.setString('access_token', token);
        await prefs.setString('refresh_token', refresh);
        if (user != null) await prefs.setString('user', jsonEncode(user));
        if (roles != null) await prefs.setString('roles', jsonEncode(roles));
        _logger.d('[DEBUG] Datos guardados en SharedPreferences');
        if (!mounted) {
          _logger.d('[DEBUG] Widget desmontado antes de navegar');
          return;
        }
        final normalizedRole = (primaryRole ?? '').trim().toLowerCase();
        _logger.d('[DEBUG] Rol principal normalizado: "$normalizedRole"');
        if (normalizedRole == 'seguridad') {
          _logger.d(
            '[DEBUG] Navegando a /seguridad-dashboard como pantalla principal',
          );
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/seguridad-dashboard', (route) => false);
        } else {
          _logger.d('[DEBUG] Navegando a /navbar');
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/navbar', (route) => false);
        }
      } else {
        _logger.d('[DEBUG] Error en login, status: ${response.statusCode}');
        final error = jsonDecode(response.body);
        _logger.d('[DEBUG] Mensaje de error recibido: ${error['detail']}');
        if (!mounted) return;
        _showError(error['detail'] ?? 'Error de login');
      }
    } catch (e) {
      _logger.d('[DEBUG] Excepción en login: $e');
      _showError('Error de conexión: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: Center(
          child: Card(
            elevation: 8,
            child: Container(
              padding: const EdgeInsets.all(32.0),
              constraints: const BoxConstraints(maxWidth: 350),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const FlutterLogo(size: 100),
                    _gap(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        "Welcome to Flutter!",
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        "Enter your email and password to continue.",
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    _gap(),
                    TextFormField(
                      controller: _emailController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter some text';
                        }
                        bool emailValid = RegExp(
                          r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$",
                        ).hasMatch(value);
                        if (!emailValid) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        hintText: 'Enter your email',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    _gap(),
                    TextFormField(
                      controller: _passwordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter some text';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                      obscureText: !_isPasswordVisible,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        hintText: 'Enter your password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),
                    _gap(),
                    CheckboxListTile(
                      value: _rememberMe,
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _rememberMe = value;
                        });
                      },
                      title: const Text('Remember me'),
                      controlAffinity: ListTileControlAffinity.leading,
                      dense: true,
                      contentPadding: const EdgeInsets.all(0),
                    ),
                    _gap(),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(10.0),
                          child: Text(
                            'Sign in',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        onPressed: () {
                          if (_formKey.currentState?.validate() ?? false) {
                            _login(
                              _emailController.text.trim(),
                              _passwordController.text.trim(),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _gap() => const SizedBox(height: 16);
}
