import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/attendance_model.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/auth_provider.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  @override
  _AttendanceHistoryScreenState createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAttendance());
  }

  void _loadAttendance() {
    final attendanceProvider =
    Provider.of<AttendanceProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.user == null) return;

    // Limpiar registros previos
    attendanceProvider.clearAttendance();

    // Cargar asistencia del usuario autenticado usando la misma lógica que admin
    attendanceProvider.loadMyAttendance(
      date: _selectedDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final user = Provider.of<AuthProvider>(context).user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Mi Historial de Asistencia')),
        body: Center(child: Text('No hay usuario logueado')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Mi Historial de Asistencia')),
      body: Column(
        children: [
          _buildDateSelector(),
          Divider(),
          _buildDailySummary(attendanceProvider),
          Divider(),
          Expanded(
            child: attendanceProvider.isLoading
                ? Center(child: CircularProgressIndicator())
                : attendanceProvider.attendanceList.isEmpty
                ? Center(child: Text('No hay registros para esta fecha'))
                : ListView.builder(
              itemCount: attendanceProvider.attendanceList.length,
              itemBuilder: (context, index) {
                final attendance =
                attendanceProvider.attendanceList[index];
                return _buildAttendanceCard(attendance);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Fecha: ${_dateFormat.format(_selectedDate)}',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: Icon(Icons.calendar_today),
            onPressed: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (picked != null && picked != _selectedDate) {
                setState(() => _selectedDate = picked);
                _loadAttendance();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDailySummary(AttendanceProvider attendanceProvider) {
    final entries = attendanceProvider.attendanceList
        .where((a) => a.tipoRegistro == 'entrada')
        .length;
    final exits = attendanceProvider.attendanceList
        .where((a) => a.tipoRegistro == 'salida')
        .length;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem('Entradas', entries, Colors.green),
          _buildSummaryItem('Salidas', exits, Colors.red),
          _buildSummaryItem('Total', entries + exits, Colors.blue),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String title, int count, Color color) {
    return Column(
      children: [
        Text(
          count.toString(),
          style:
          TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
        ),
        Text(title, style: TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _buildAttendanceCard(Attendance attendance) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Icon(
          attendance.tipoRegistro == 'entrada' ? Icons.login : Icons.logout,
          color: attendance.tipoRegistro == 'entrada' ? Colors.green : Colors.red,
        ),
        title: Text(
          attendance.tipoRegistro.toUpperCase(),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: attendance.tipoRegistro == 'entrada' ? Colors.green : Colors.red,
          ),
        ),
        subtitle: Text(DateFormat('HH:mm:ss').format(attendance.hora)),
        trailing: Chip(
          label: Text(attendance.metodoRegistro),
          backgroundColor: attendance.metodoRegistro == 'qr' ? Colors.blue : Colors.orange,
        ),
      ),
    );
  }
}
