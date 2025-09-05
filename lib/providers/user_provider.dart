import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';

class UserProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<User> _users = [];
  bool _isLoading = false;
  String? _error;

  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/usuarios');
      if (response['success']) {
        _users = (response['data'] as List)
            .map((userJson) => User.fromJson(userJson))
            .toList();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createUser(Map<String, dynamic> userData) async {
    try {
      final response = await _apiService.post('/usuarios', userData);
      if (response['success']) {
        await loadUsers(); // Recargar la lista
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateUser(int userId, Map<String, dynamic> userData) async {
    try {
      final response = await _apiService.put('/usuarios/$userId', userData);
      if (response['success']) {
        await loadUsers(); // Recargar la lista
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deactivateUser(int userId) async {
    try {
      final response = await _apiService.delete('/usuarios/$userId');
      if (response['success']) {
        await loadUsers(); // Recargar la lista
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}