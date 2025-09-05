import 'package:intl/intl.dart';

class QRCode {
  final int id;
  final int usuarioId;
  final String codigoHash;
  final DateTime fechaGeneracion;
  final DateTime validoHasta;
  final bool utilizado;
  final String? nombreCompleto;
  final String? cargo;

  QRCode({
    required this.id,
    required this.usuarioId,
    required this.codigoHash,
    required this.fechaGeneracion,
    required this.validoHasta,
    required this.utilizado,
    this.nombreCompleto,
    this.cargo,
  });

  factory QRCode.fromJson(Map<String, dynamic> json) {
    return QRCode(
      id: json['id'],
      usuarioId: json['usuario_id'],
      codigoHash: json['codigo_hash'],
      fechaGeneracion: DateTime.parse(json['fecha_generacion']),
      validoHasta: DateTime.parse(json['valido_hasta']),
      utilizado: json['utilizado'] == 1 || json['utilizado'] == true,
      nombreCompleto: json['nombre_completo'],
      cargo: json['cargo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'usuario_id': usuarioId,
      'codigo_hash': codigoHash,
      'fecha_generacion': fechaGeneracion.toIso8601String(),
      'valido_hasta': validoHasta.toIso8601String(),
      'utilizado': utilizado,
      'nombre_completo': nombreCompleto,
      'cargo': cargo,
    };
  }

  bool get estaExpirado => validoHasta.isBefore(DateTime.now());
  bool get esValido => !utilizado && !estaExpirado;

  String get tiempoRestante {
    final now = DateTime.now();
    if (estaExpirado) return 'Expirado';

    final difference = validoHasta.difference(now);
    if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ${difference.inSeconds.remainder(60)}s';
    } else {
      return '${difference.inSeconds}s';
    }
  }

  String get estado {
    if (utilizado) return 'Utilizado';
    if (estaExpirado) return 'Expirado';
    return 'Válido';
  }

  String get fechaGeneracionFormateada {
    return DateFormat('dd/MM/yyyy HH:mm').format(fechaGeneracion);
  }

  String get validoHastaFormateado {
    return DateFormat('dd/MM/yyyy HH:mm').format(validoHasta);
  }

  @override
  String toString() {
    return 'QRCode{id: $id, usuarioId: $usuarioId, codigoHash: $codigoHash, utilizado: $utilizado, expirado: $estaExpirado}';
  }
}

class QRValidationResult {
  final bool isValid;
  final String message;
  final QRCode? qrCode;

  QRValidationResult({
    required this.isValid,
    required this.message,
    this.qrCode,
  });

  factory QRValidationResult.valid(QRCode qrCode) {
    return QRValidationResult(
      isValid: true,
      message: 'QR válido',
      qrCode: qrCode,
    );
  }

  factory QRValidationResult.invalid(String message) {
    return QRValidationResult(
      isValid: false,
      message: message,
    );
  }

  factory QRValidationResult.fromApiResponse(Map<String, dynamic> response) {
    if (response['success'] == true && response['valid'] == true) {
      return QRValidationResult.valid(QRCode.fromJson(response['data']));
    } else {
      return QRValidationResult.invalid(response['reason'] ?? 'QR inválido');
    }
  }
}