import 'package:flutter/material.dart';
import '../models/user_model.dart';

class UserCard extends StatelessWidget {
  final User user;
  final VoidCallback onTap;
  final bool showStatus;

  const UserCard({
    required this.user,
    required this.onTap,
    this.showStatus = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: user.isAdmin ? Colors.blue : Colors.green,
          child: Text(
            user.nombreCompleto.split(' ').map((n) => n[0]).take(2).join(),
            style: TextStyle(color: Colors.white),
          ),
        ),
        title: Text(user.nombreCompleto),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.cargo),
            Text('@${user.username}'),
            if (showStatus)
              Text(
                user.activo ? 'Activo' : 'Inactivo',
                style: TextStyle(
                  color: user.activo ? Colors.green : Colors.red,
                ),
              ),
          ],
        ),
        trailing: Chip(
          label: Text(user.isAdmin ? 'Admin' : 'Empleado'),
          backgroundColor: user.isAdmin ? Colors.blue : Colors.green,
        ),
        onTap: onTap,
      ),
    );
  }
}