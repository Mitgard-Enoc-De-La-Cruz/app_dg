import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../employee/attendance_history_screen.dart';
import 'user_list_screen.dart';
import 'qr_scanner_screen.dart';
import 'manual_attendance_screen.dart';
import '../shared/profile_screen.dart';
import '../../widgets/custom_app_bar.dart'; // <-- Importa tu CustomAppBar

class AdminHome extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user!;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Panel de Administración',
        showBackButton: false,
        showProfileButton: true,
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: EdgeInsets.all(16),
        children: [
          _buildFeatureCard(
            context,
            icon: Icons.people,
            title: 'Gestión de Usuarios',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => UserListScreen()),
              );
            },
          ),
          _buildFeatureCard(
            context,
            icon: Icons.qr_code_scanner,
            title: 'Escanear QR',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => QrScannerScreen()),
              );
            },
          ),
          _buildFeatureCard(
            context,
            icon: Icons.add_circle,
            title: 'Registro Manual',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ManualAttendanceScreen()),
              );
            },
          ),
          _buildFeatureCard(
            context,
            icon: Icons.history,
            title: 'Mi Asistencia',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AttendanceHistoryScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(BuildContext context, {required IconData icon, required String title, required VoidCallback onTap}) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Theme.of(context).primaryColor),
            SizedBox(height: 10),
            Text(title, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
