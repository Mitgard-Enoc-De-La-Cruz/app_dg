import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../services/api_service.dart';

class ManualAttendanceScreen extends StatefulWidget {
  @override
  _ManualAttendanceScreenState createState() => _ManualAttendanceScreenState();
}

class _ManualAttendanceScreenState extends State<ManualAttendanceScreen> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedUserId;
  String? _selectedType;
  String _observaciones = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).loadUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text('Registro Manual')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Selector de usuario
              DropdownButtonFormField<int>(
                decoration: InputDecoration(
                  labelText: 'Seleccionar Usuario',
                  border: OutlineInputBorder(),
                ),
                value: _selectedUserId,
                items: userProvider.users
                    .where((user) => user.activo)
                    .map((user) => DropdownMenuItem<int>(
                  value: user.id,
                  child: Text(user.nombreCompleto),
                ))
                    .toList(),
                onChanged: (value) => setState(() => _selectedUserId = value),
                validator: (value) =>
                value == null ? 'Seleccione un usuario' : null,
              ),
              SizedBox(height: 16),
              // Selector de tipo (entrada/salida)
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Tipo de Registro',
                  border: OutlineInputBorder(),
                ),
                value: _selectedType,
                items: [
                  DropdownMenuItem(value: 'entrada', child: Text('Entrada')),
                  DropdownMenuItem(value: 'salida', child: Text('Salida')),
                ],
                onChanged: (value) => setState(() => _selectedType = value),
                validator: (value) =>
                value == null ? 'Seleccione el tipo' : null,
              ),
              SizedBox(height: 16),
              // Campo de observaciones
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Observaciones (opcional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onChanged: (value) => _observaciones = value,
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submitForm,
                child: Text('Registrar Asistencia'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        final apiService = ApiService();
        final response = await apiService.post('/asistencia/registrar', {
          'usuario_id': _selectedUserId,
          'tipo_registro': _selectedType,
          'metodo_registro': 'manual',
          'observaciones': _observaciones,
        });

        if (response['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Asistencia registrada exitosamente')),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}