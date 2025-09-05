import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../models/config_model.dart';
import '../../widgets/loading_indicator.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ApiService _apiService = ApiService();
  List<Config> _configs = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadConfigs();
  }

  Future<void> _loadConfigs() async {
    try {
      final response = await _apiService.get('/config');
      if (response['success']) {
        setState(() {
          _configs = (response['data'] as List)
              .map((configJson) => Config.fromJson(configJson))
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _updateConfig(Config config, String newValue) async {
    try {
      final response = await _apiService.put('/config/${config.clave}', {
        'valor': newValue,
      });

      if (response['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Configuración actualizada')),
        );
        await _loadConfigs(); // Recargar configuraciones
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      appBar: AppBar(title: Text('Configuración')),
      body: _isLoading
          ? LoadingIndicator()
          : _error != null
          ? Center(child: Text('Error: $_error'))
          : ListView(
        children: [
          // Información del usuario
          _buildUserSection(user!),
          Divider(),

          // Configuraciones del sistema
          _buildConfigSection(),

          // Opciones de la app
          _buildAppSection(),
        ],
      ),
    );
  }

  Widget _buildUserSection(User user) {
    return ListTile(
      leading: CircleAvatar(child: Icon(Icons.person)),
      title: Text(user.nombreCompleto),
      subtitle: Text('${user.cargo} - ${user.isAdmin ? 'Administrador' : 'Empleado'}'),
      trailing: Chip(
        label: Text(user.activo ? 'Activo' : 'Inactivo'),
        backgroundColor: user.activo ? Colors.green : Colors.red,
      ),
    );
  }

  Widget _buildConfigSection() {
    final systemConfig = SystemConfig.fromConfigList(_configs);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Configuración del Sistema',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          _buildConfigItem(
            'Validez QR (minutos)',
            systemConfig.qrValidityMinutes.toString(),
            SystemConfig.qrValidityKey,
            isNumber: true,
          ),
          _buildConfigItem(
            'Nombre de Empresa',
            systemConfig.companyName,
            SystemConfig.companyNameKey,
          ),
          _buildConfigItem(
            'Versión del Sistema',
            systemConfig.systemVersion,
            SystemConfig.systemVersionKey,
            editable: false,
          ),
        ],
      ),
    );
  }

  Widget _buildConfigItem(String label, String value, String configKey,
      {bool isNumber = false, bool editable = true}) {
    final config = _configs.firstWhere((c) => c.clave == configKey);

    return ListTile(
      title: Text(label),
      subtitle: Text(value),
      trailing: editable
          ? IconButton(
        icon: Icon(Icons.edit),
        onPressed: () => _showEditDialog(config, isNumber),
      )
          : null,
    );
  }

  Widget _buildAppSection() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Opciones de la Aplicación',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          SwitchListTile(
            title: Text('Notificaciones'),
            subtitle: Text('Recibir notificaciones de recordatorio'),
            value: true,
            onChanged: (value) {},
          ),
          SwitchListTile(
            title: Text('Modo Oscuro'),
            subtitle: Text('Activar tema oscuro'),
            value: false,
            onChanged: (value) {},
          ),
          ListTile(
            title: Text('Acerca de'),
            subtitle: Text('Información de la aplicación'),
            trailing: Icon(Icons.info),
            onTap: () => _showAboutDialog(),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(Config config, bool isNumber) {
    final controller = TextEditingController(text: config.valor);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Editar ${config.clave}'),
        content: TextField(
          controller: controller,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            labelText: 'Nuevo valor',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              _updateConfig(config, controller.text);
              Navigator.pop(context);
            },
            child: Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    final systemConfig = SystemConfig.fromConfigList(_configs);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Acerca de'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sistema de Asistencia con QR', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Versión: ${systemConfig.systemVersion}'),
            Text('Empresa: ${systemConfig.companyName}'),
            SizedBox(height: 16),
            Text('Desarrollado para gestión de asistencia mediante códigos QR.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}