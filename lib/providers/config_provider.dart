import 'package:flutter/foundation.dart';
import '../services/config_service.dart';
import '../models/config_model.dart';

class ConfigProvider with ChangeNotifier {
  final ConfigService _configService = ConfigService();
  SystemConfig? _systemConfig;
  bool _isLoading = false;
  String? _error;

  SystemConfig? get systemConfig => _systemConfig;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSystemConfig() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _systemConfig = await _configService.getSystemConfig();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateConfig(String key, String value) async {
    try {
      final success = await _configService.updateConfig(key, value);
      if (success) {
        await loadSystemConfig(); // Recargar configuración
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