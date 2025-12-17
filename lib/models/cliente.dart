class Cliente {
  final int idCliente;
  final String nombre;
  final String email;

  const Cliente({
    required this.idCliente,
    required this.nombre,
    required this.email,
  });

  factory Cliente.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['idCliente'] ?? json['id'];
    final int parsedId = _parseInt(rawId);

    final String nombre = (json['nombre'] ?? '').toString();
    final String email = (json['email'] ?? '').toString();

    return Cliente(
      idCliente: parsedId,
      nombre: nombre,
      email: email,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'email': email,
    };
  }
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}
