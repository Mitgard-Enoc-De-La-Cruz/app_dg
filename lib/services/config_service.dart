import '../models/config_model.dart';
import './api_service.dart';

class ConfigService {
  final ApiService _apiService = ApiService();

  static final ConfigService _instance = ConfigService._internal();
  factory ConfigService() => _instance;
  ConfigService._internal();

  Future<List<Config>> getAllConfigs() async {
    try {
      final response = await _apiService.get('/config');
      if (response['success']) {
        return (response['data'] as List)
            .map((configJson) => Config.fromJson(configJson))
            .toList();
      }
      throw Exception('Error al obtener configuraciones');
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<Config> getConfigByKey(String key) async {
    try {
      final response = await _apiService.get('/config/$key');
      if (response['success']) {
        return Config.fromJson(response['data']);
      }
      throw Exception('Configuración no encontrada');
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<bool> updateConfig(String key, String value) async {
    try {
      final response = await _apiService.put('/config/$key', {'valor': value});
      return response['success'];
    } catch (e) {
      throw Exception('Error al actualizar configuración: $e');
    }
  }

  Future<int> getQRValidity() async {
    try {
      final config = await getConfigByKey('qr_validez_minutos');
      return config.intValue;
    } catch (e) {
      return 5; // Valor por defecto
    }
  }

  Future<String> getCompanyName() async {
    try {
      final config = await getConfigByKey('empresa_nombre');
      return config.valor;
    } catch (e) {
      return 'Mi Empresa'; // Valor por defecto
    }
  }

  Future<SystemConfig> getSystemConfig() async {
    final configs = await getAllConfigs();
    return SystemConfig.fromConfigList(configs);
  }
}