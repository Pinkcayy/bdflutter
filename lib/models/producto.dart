class Producto {
  final int idProd;
  final String nombre;
  final double precio;

  const Producto({
    required this.idProd,
    required this.nombre,
    required this.precio,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['idProd'] ?? json['id'] ?? json['idProducto'];
    final int parsedId = _parseInt(rawId);

    final String nombre = (json['nombre'] ?? '').toString();
    final dynamic rawPrecio = json['precio'] ?? 0;
    final double precio = (rawPrecio is num)
        ? rawPrecio.toDouble()
        : double.tryParse(rawPrecio.toString()) ?? 0;

    return Producto(
      idProd: parsedId,
      nombre: nombre,
      precio: precio,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'precio': precio,
    };
  }
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}
