import 'dart:async';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRService {
  final MobileScannerController controller = MobileScannerController();
  final StreamController<String> _qrStreamController = StreamController<String>.broadcast();
  bool _isTorchOn = false;

  Stream<String> get qrStream => _qrStreamController.stream;

  void startScanning() {
    controller.start();
    controller.barcodes.listen((barcode) {
      if (barcode.barcodes.isNotEmpty) {
        final String qrData = barcode.barcodes.first.rawValue ?? '';
        if (qrData.isNotEmpty) {
          _qrStreamController.add(qrData);
        }
      }
    });
  }

  void stopScanning() {
    controller.stop();
  }

  Future<void> toggleTorch() async {
    try {
      await controller.toggleTorch();
      // Actualizar el estado de la antorcha
      _isTorchOn = !_isTorchOn;
    } catch (e) {
      print('Error al alternar antorcha: $e');
    }
  }

  Future<void> switchCamera() async {
    try {
      await controller.switchCamera();
    } catch (e) {
      print('Error al cambiar cámara: $e');
    }
  }

  Future<void> dispose() async {
    stopScanning();
    await _qrStreamController.close();
    await controller.dispose();
  }

  Future<bool> get hasTorch async {
    try {
      final currentState = _isTorchOn;
      await controller.toggleTorch();
      await controller.toggleTorch(); // Volver al estado original
      _isTorchOn = currentState;
      return true; // Si no falla, asumimos que tiene antorcha
    } catch (e) {
      return false;
    }
  }

  Future<bool> get isTorchOn async {
    return _isTorchOn;
  }
}