class Usuario {
  String id;
  String nombre;
  String email;
  String rol;
  DateTime fechaRegistro;

  Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    this.rol = 'usuario',
    required this.fechaRegistro,
  });

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'email': email,
      'rol': rol,
      'fechaRegistro': fechaRegistro,
    };
  }

  factory Usuario.fromMap(String id, Map<String, dynamic> map) {
    return Usuario(
      id: id,
      nombre: map['nombre'] ?? '',
      email: map['email'] ?? '',
      rol: map['rol'] ?? 'usuario',
      fechaRegistro: (map['fechaRegistro'] as DateTime),
    );
  }
}