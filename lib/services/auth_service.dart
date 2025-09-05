import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/env.dart';
import '../models/user_model.dart';

class AuthService {
  final String baseUrl = Env.baseUrl;

  /// Login del usuario
  Future<User> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final token = data['token'];
      final userData = data['user'];

      if (token == null || userData == null) {
        throw Exception('Respuesta inválida del servidor');
      }

      // Guardar token y usuario en SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setString('user_data', jsonEncode(userData));

      return User.fromJson(userData);
    } else {
      throw Exception('Error al iniciar sesión: ${response.body}');
    }
  }

  /// Obtener usuario actual
  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userJson = prefs.getString('user_data');

    if (token == null) return null;

    // Si tenemos usuario guardado, lo devolvemos directamente
    if (userJson != null) {
      try {
        return User.fromJson(jsonDecode(userJson));
      } catch (_) {}
    }

    // Si no hay usuario guardado, hacemos la petición al backend
    final response = await http.get(
      Uri.parse('$baseUrl/auth/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['user'];
      await prefs.setString('user_data', jsonEncode(data)); // guardamos para la próxima
      return User.fromJson(data);
    } else {
      throw Exception('No se pudo obtener el usuario actual');
    }
  }

  /// Cerrar sesión
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token != null) {
      try {
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      } catch (_) {
        // ignorar errores de red al cerrar sesión
      }
    }

    // Limpiar datos locales
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
    await prefs.remove('token_expiry');
  }
}
