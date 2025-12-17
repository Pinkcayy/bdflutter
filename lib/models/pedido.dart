class PedidoProducto {
  final int idProd;
  final String nombreProducto;
  final int cantidad;
  final double precio;
  final double subtotal;

  const PedidoProducto({
    required this.idProd,
    required this.nombreProducto,
    required this.cantidad,
    required this.precio,
    required this.subtotal,
  });

  factory PedidoProducto.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['idProd'] ?? json['idProducto'] ?? json['id'];
    final int parsedId = _parseInt(rawId);

    final String nombre = (json['nombreProducto'] ?? json['nombre'] ?? '').toString();
    final int cantidad = _parseInt(json['cantidad']);
    final double precio = _parseDouble(json['precio'] ?? json['precioUnitario'] ?? 0);
    final double subtotal = _parseDouble(json['subtotal'] ?? 0);

    return PedidoProducto(
      idProd: parsedId,
      nombreProducto: nombre,
      cantidad: cantidad,
      precio: precio,
      subtotal: subtotal,
    );
  }

  /// Para crear pedido: el backend espera idProd + cantidad
  Map<String, dynamic> toJson() {
    return {
      'idProd': idProd,
      'cantidad': cantidad,
    };
  }
}

class Pedido {
  final int idPedido;
  final int idCliente;
  final String nombreCliente;
  final DateTime fecha;
  final double total;
  final List<PedidoProducto> productos;

  const Pedido({
    required this.idPedido,
    required this.idCliente,
    required this.nombreCliente,
    required this.fecha,
    required this.total,
    required this.productos,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    final int id = _parseInt(json['idPedido'] ?? json['id']);

    final int idCliente = _parseInt(json['idCliente'] ?? 0);

    final String nombreCliente = (json['nombreCliente'] ?? '').toString();

    final String fechaStr = (json['fecha'] ?? '').toString();
    final DateTime fecha = fechaStr.isNotEmpty ? DateTime.parse(fechaStr) : DateTime.now();

    final double total = _parseDouble(json['total'] ?? 0);

    final List<dynamic> list = (json['productos'] ?? []) as List<dynamic>;
    final List<Map<String, dynamic>> productosJson =
        list.map((e) => Map<String, dynamic>.from(e as Map)).toList();

    final productos = productosJson.map(PedidoProducto.fromJson).toList();

    return Pedido(
      idPedido: id,
      idCliente: idCliente,
      nombreCliente: nombreCliente,
      fecha: fecha,
      total: total,
      productos: productos,
    );
  }
}

// helpers
int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

double _parseDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0.0;
}
