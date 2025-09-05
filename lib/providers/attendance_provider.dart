import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/attendance_model.dart';

class AttendanceProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Attendance> _attendanceList = [];
  bool _isLoading = false;
  String? _error;

  List<Attendance> get attendanceList => _attendanceList;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Limpia la lista de asistencias
  void clearAttendance() {
    _attendanceList = [];
    _error = null;
    notifyListeners();
  }

  /// Lógica común para construir endpoint con fecha
  String _buildDateQuery(String baseEndpoint, DateTime? date) {
    if (date == null) return baseEndpoint;
    final dateStr = date.toIso8601String().split('T')[0];
    return '$baseEndpoint${baseEndpoint.contains('?') ? '&' : '?'}startDate=$dateStr&endDate=$dateStr';
  }

  /// Carga la asistencia de un usuario específico (admin)
  Future<void> loadUserAttendance(int userId, {DateTime? date}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      String endpoint = '/asistencia?usuario_id=$userId';
      endpoint = _buildDateQuery(endpoint, date);

      final response = await _apiService.get(endpoint);

      if (response['success']) {
        _attendanceList = (response['data'] as List)
            .map((json) => Attendance.fromJson(json))
            .toList();
      } else {
        _attendanceList = [];
        _error = 'No se pudieron cargar los registros';
      }
    } catch (e) {
      _attendanceList = [];
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Carga todos los registros entre fechas (admin)
  Future<void> loadAllAttendance(DateTime startDate, DateTime endDate) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final startStr = startDate.toIso8601String().split('T')[0];
      final endStr = endDate.toIso8601String().split('T')[0];
      final endpoint = '/asistencia?startDate=$startStr&endDate=$endStr';

      final response = await _apiService.get(endpoint);

      if (response['success']) {
        _attendanceList = (response['data'] as List)
            .map((json) => Attendance.fromJson(json))
            .toList();
      } else {
        _attendanceList = [];
        _error = 'No se pudieron cargar los registros';
      }
    } catch (e) {
      _attendanceList = [];
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Carga los registros propios del usuario autenticado
  Future<void> loadMyAttendance({DateTime? date}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      String endpoint = '/asistencia/mis-registros';
      endpoint = _buildDateQuery(endpoint, date);

      final response = await _apiService.get(endpoint);

      if (response['success']) {
        _attendanceList = (response['data'] as List)
            .map((json) => Attendance.fromJson(json))
            .toList();
      } else {
        _attendanceList = [];
        _error = 'No se pudieron cargar los registros';
      }
    } catch (e) {
      _attendanceList = [];
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Registrar asistencia
  Future<bool> registerAttendance(Map<String, dynamic> attendanceData) async {
    try {
      final response =
      await _apiService.post('/asistencia/registrar', attendanceData);
      return response['success'];
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Limpiar error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
