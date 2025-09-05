import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/attendance_model.dart';

class AttendanceCard extends StatelessWidget {
  final Attendance attendance;
  final VoidCallback? onTap;

  const AttendanceCard({
    required this.attendance,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEntry = attendance.tipoRegistro == 'entrada';
    final icon = isEntry ? Icons.login : Icons.logout;
    final color = isEntry ? Colors.green : Colors.red;
    final methodColor = attendance.metodoRegistro == 'qr' ? Colors.blue : Colors.orange;

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          isEntry ? 'ENTRADA' : 'SALIDA',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DateFormat('dd/MM/yyyy').format(attendance.fecha)),
            Text(DateFormat('HH:mm:ss').format(attendance.hora)),
            if (attendance.observaciones != null)
              Text(
                'Obs: ${attendance.observaciones!}',
                style: TextStyle(fontStyle: FontStyle.italic),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        trailing: Chip(
          label: Text(
            attendance.metodoRegistro.toUpperCase(),
            style: TextStyle(fontSize: 12, color: Colors.white),
          ),
          backgroundColor: methodColor,
        ),
        onTap: onTap,
      ),
    );
  }
}

class AttendanceSummaryCard extends StatelessWidget {
  final int entries;
  final int exits;
  final DateTime date;

  const AttendanceSummaryCard({
    required this.entries,
    required this.exits,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Resumen del ${DateFormat('dd/MM/yyyy').format(date)}',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Entradas', entries, Colors.green),
                _buildStatItem('Salidas', exits, Colors.red),
                _buildStatItem('Total', entries + exits, Colors.blue),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
        ),
        Text(label, style: TextStyle(color: Colors.grey)),
      ],
    );
  }
}