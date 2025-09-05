import 'package:flutter/material.dart';

class ErrorMessage extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final IconData icon;

  const ErrorMessage({
    required this.message,
    this.onRetry,
    this.icon = Icons.error_outline,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 20),
            if (onRetry != null)
              ElevatedButton(
                onPressed: onRetry,
                child: Text('Reintentar'),
              ),
          ],
        ),
      ),
    );
  }
}

class NetworkErrorMessage extends StatelessWidget {
  final VoidCallback onRetry;

  const NetworkErrorMessage({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ErrorMessage(
      message: 'Error de conexión. Verifica tu conexión a internet e intenta nuevamente.',
      onRetry: onRetry,
      icon: Icons.wifi_off,
    );
  }
}