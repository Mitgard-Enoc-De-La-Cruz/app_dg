import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user!;

    return Scaffold(
      appBar: AppBar(title: Text('Mi Perfil')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.blue,
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(height: 20),
            _buildProfileItem('Nombre Completo', user.nombreCompleto),
            _buildProfileItem('Usuario', user.username),
            _buildProfileItem('Email', user.email ?? 'No especificado'),
            _buildProfileItem('DNI', user.dni),
            _buildProfileItem('Cargo', user.cargo),
            _buildProfileItem('Teléfono', user.telefono ?? 'No especificado'),
            _buildProfileItem('Rol', user.isAdmin ? 'Administrador' : 'Empleado'),
            _buildProfileItem('Estado', user.activo ? 'Activo' : 'Inactivo'),
            SizedBox(height: 20),
            if (user.direccion != null)
              _buildProfileItem('Dirección', user.direccion!),
            if (user.fechaNacimiento != null)
              _buildProfileItem('Fecha Nacimiento', user.fechaNacimiento!),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: TextStyle(fontSize: 16),
          ),
          Divider(),
        ],
      ),
    );
  }
}