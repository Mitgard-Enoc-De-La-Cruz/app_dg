import 'package:intl/intl.dart';

class Attendance {
  final int id;
  final int usuarioId;
  final DateTime fecha;
  final DateTime hora;
  final String tipoRegistro;
  final String metodoRegistro;
  final int? creadoPor;
  final String? observaciones;
  final String? nombreCompleto;
  final String? cargo;

  Attendance({
    required this.id,
    required this.usuarioId,
    required this.fecha,
    required this.hora,
    required this.tipoRegistro,
    required this.metodoRegistro,
    this.creadoPor,
    this.observaciones,
    this.nombreCompleto,
    this.cargo,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    DateTime parseHoraPeru(String dateString) {
      final fechaUtc = DateTime.parse(dateString);
      return fechaUtc.subtract(Duration(hours: 5)); // Restar 5 horas para Perú
    }

    // Debug para verificar la conversión
    final fechaConvertida = parseHoraPeru(json['fecha']);
    final horaConvertida = parseHoraPeru(json['hora']);

    return Attendance(
      id: json['id'],
      usuarioId: json['usuario_id'],
      fecha: fechaConvertida,
      hora: horaConvertida,
      tipoRegistro: json['tipo_registro'],
      metodoRegistro: json['metodo_registro'],
      creadoPor: json['creado_por'],
      observaciones: json['observaciones'],
      nombreCompleto: json['nombre_completo'],
      cargo: json['cargo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'usuario_id': usuarioId,
      'fecha': fecha.toIso8601String(),
      'hora': hora.toIso8601String(),
      'tipo_registro': tipoRegistro,
      'metodo_registro': metodoRegistro,
      'creado_por': creadoPor,
      'observaciones': observaciones,
      'nombre_completo': nombreCompleto,
      'cargo': cargo,
    };
  }

  String get fechaFormateada {
    return DateFormat('dd/MM/yyyy').format(fecha);
  }

  String get horaFormateada {
    return DateFormat('HH:mm:ss').format(hora);
  }

  String get fechaHoraFormateada {
    return DateFormat('dd/MM/yyyy HH:mm:ss').format(hora);
  }

  // Para debugging
  @override
  String toString() {
    return 'Attendance{id: $id, hora: $horaFormateada, tipo: $tipoRegistro}';
  }
}