import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../services/api_service.dart';

class QrScannerScreen extends StatefulWidget {
  @override
  _QrScannerScreenState createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController cameraController = MobileScannerController();
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Escanear QR')),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) async {
              if (!_isProcessing) {
                _isProcessing = true; // Bloqueamos mientras procesamos
                final List<Barcode> barcodes = capture.barcodes;
                for (final barcode in barcodes) {
                  await _processQrCode(barcode.rawValue!);
                  break; // Procesamos solo el primero detectado
                }
              }
            },
          ),
          if (_isProcessing)
            Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }

  Future<void> _processQrCode(String qrData) async {
    try {
      // Opcional: detener la cámara mientras procesamos
      cameraController.stop();

      final apiService = ApiService();
      final response = await apiService.get('/qr/$qrData');

      if (response['success'] && response['valid']) {
        // Esperamos a que el usuario cierre el diálogo antes de continuar
        await _showConfirmationDialog(response['data']);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('QR inválido: ${response['reason']}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      _isProcessing = false; // Desbloqueamos después de cerrar diálogo
      cameraController.start(); // Reiniciamos la cámara
      if (mounted) setState(() {});
    }
  }

  Future<void> _showConfirmationDialog(dynamic qrData) async {
    return showDialog(
      context: context,
      barrierDismissible: false, // Evita cerrar tocando fuera
      builder: (context) => AlertDialog(
        title: Text('Registrar Asistencia'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Empleado: ${qrData['nombre_completo']}'),
            Text('Cargo: ${qrData['cargo']}'),
            SizedBox(height: 10),
            Text('¿Registrar entrada o salida?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await _registerAttendance(qrData['usuario_id'], 'entrada');
            },
            child: Text('Entrada'),
          ),
          TextButton(
            onPressed: () async {
              await _registerAttendance(qrData['usuario_id'], 'salida');
            },
            child: Text('Salida'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Cerrar diálogo
            },
            child: Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  Future<void> _registerAttendance(int userId, String tipo) async {
    try {
      final apiService = ApiService();
      final response = await apiService.post('/asistencia/registrar', {
        'usuario_id': userId,
        'metodo_registro': 'manual',
        'tipo_registro': tipo,
      });

      if (response['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Asistencia registrada exitosamente')),
        );
        Navigator.pop(context); // Cierra el diálogo
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al registrar asistencia: $e')),
      );
    }
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }
}
