class Config {
  final int id;
  final String clave;
  final String valor;
  final String? descripcion;

  Config({
    required this.id,
    required this.clave,
    required this.valor,
    this.descripcion,
  });

  factory Config.fromJson(Map<String, dynamic> json) {
    return Config(
      id: json['id'],
      clave: json['clave'],
      valor: json['valor'],
      descripcion: json['descripcion'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clave': clave,
      'valor': valor,
      'descripcion': descripcion,
    };
  }

  int get intValue => int.tryParse(valor) ?? 0;
  bool get boolValue => valor.toLowerCase() == 'true';
  double get doubleValue => double.tryParse(valor) ?? 0.0;

  @override
  String toString() {
    return 'Config{clave: $clave, valor: $valor, descripcion: $descripcion}';
  }
}

class SystemConfig {
  static const String qrValidityKey = 'qr_validez_minutos';
  static const String companyNameKey = 'empresa_nombre';
  static const String systemVersionKey = 'version_sistema';

  final int qrValidityMinutes;
  final String companyName;
  final String systemVersion;

  SystemConfig({
    required this.qrValidityMinutes,
    required this.companyName,
    required this.systemVersion,
  });

  factory SystemConfig.fromConfigList(List<Config> configs) {
    int qrValidity = 5;
    String companyName = 'Mi Empresa';
    String systemVersion = '1.0.0';

    for (final config in configs) {
      switch (config.clave) {
        case qrValidityKey:
          qrValidity = config.intValue;
          break;
        case companyNameKey:
          companyName = config.valor;
          break;
        case systemVersionKey:
          systemVersion = config.valor;
          break;
      }
    }

    return SystemConfig(
      qrValidityMinutes: qrValidity,
      companyName: companyName,
      systemVersion: systemVersion,
    );
  }
}