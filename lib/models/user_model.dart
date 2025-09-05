class User {
  final int id;
  final String username;
  final String email;
  final int nivelPermisos;
  final bool activo;
  final String nombreCompleto;
  final String dni;
  final String? telefono;
  final String cargo;
  final String? fechaNacimiento;
  final String? direccion;
  final String? fotoPerfil;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.nivelPermisos,
    required this.activo,
    required this.nombreCompleto,
    required this.dni,
    this.telefono,
    required this.cargo,
    this.fechaNacimiento,
    this.direccion,
    this.fotoPerfil,
  });

  /// Factory para crear desde JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] is String ? int.parse(json['id']) : json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      nivelPermisos: json['nivel_permisos'] ?? 0,
      activo: json['activo'] is bool
          ? json['activo']
          : (json['activo'] == 1 || json['activo'] == "1"),
      nombreCompleto: json['nombre_completo'] ?? '',
      dni: json['dni'] ?? '',
      telefono: json['telefono'],
      cargo: json['cargo'] ?? '',
      fechaNacimiento: json['fecha_nacimiento'],
      direccion: json['direccion'],
      fotoPerfil: json['foto_perfil'],
    );
  }

  /// Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'nivel_permisos': nivelPermisos,
      'activo': activo,
      'nombre_completo': nombreCompleto,
      'dni': dni,
      'telefono': telefono,
      'cargo': cargo,
      'fecha_nacimiento': fechaNacimiento,
      'direccion': direccion,
      'foto_perfil': fotoPerfil,
    };
  }

  /// Helpers para roles
  bool get isAdmin => nivelPermisos == 1;
  bool get isEmployee => nivelPermisos == 2;
}
