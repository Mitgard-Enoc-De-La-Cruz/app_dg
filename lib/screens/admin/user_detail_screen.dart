import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/attendance_provider.dart';
import '../../models/user_model.dart';

class UserDetailScreen extends StatefulWidget {
  final User user;

  UserDetailScreen({required this.user});

  @override
  _UserDetailScreenState createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy HH:mm');
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AttendanceProvider>(context, listen: false)
          .loadUserAttendance(widget.user.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Detalle de Usuario'),
      ),
      body: Column(
        children: [
          // Header con info del usuario
          _buildUserHeader(),
          Divider(),
          // Selector de fecha
          _buildDateSelector(),
          Divider(),
          // Lista de asistencias
          Expanded(
            child: attendanceProvider.isLoading
                ? Center(child: CircularProgressIndicator())
                : attendanceProvider.attendanceList.isEmpty
                ? Center(child: Text('No hay registros de asistencia'))
                : ListView.builder(
              itemCount: attendanceProvider.attendanceList.length,
              itemBuilder: (context, index) {
                final attendance = attendanceProvider.attendanceList[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    leading: Icon(
                      attendance.tipoRegistro == 'entrada'
                          ? Icons.login
                          : Icons.logout,
                      color: attendance.tipoRegistro == 'entrada'
                          ? Colors.green
                          : Colors.red,
                    ),
                    title: Text(
                      attendance.tipoRegistro.toUpperCase(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: attendance.tipoRegistro == 'entrada'
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                    subtitle: Text(_dateFormat.format(attendance.hora)),
                    trailing: Chip(
                      label: Text(attendance.metodoRegistro),
                      backgroundColor: attendance.metodoRegistro == 'qr'
                          ? Colors.blue
                          : Colors.orange,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                child: Icon(Icons.person, size: 30),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.user.nombreCompleto,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(widget.user.cargo),
                    Text('DNI: ${widget.user.dni}'),
                  ],
                ),
              ),
              Chip(
                label: Text(widget.user.isAdmin ? 'Admin' : 'Empleado'),
                backgroundColor: widget.user.isAdmin ? Colors.blue : Colors.green,
              ),
            ],
          ),
          SizedBox(height: 8),
          if (widget.user.telefono != null) Text('Tel: ${widget.user.telefono}'),
          if (widget.user.email != null) Text('Email: ${widget.user.email}'),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Asistencias: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}',
              style: TextStyle(fontWeight: FontWeight.bold),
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
                Provider.of<AttendanceProvider>(context, listen: false)
                    .loadUserAttendance(widget.user.id, date: picked);
              }
            },
          ),
        ],
      ),
    );
  }
}