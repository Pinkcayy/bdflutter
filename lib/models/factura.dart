class Factura {
  final int idFactura;
  final int idPedido;
  final String? nro;
  final DateTime fecha;
  final double total;

  const Factura({
    required this.idFactura,
    required this.idPedido,
    required this.nro,
    required this.fecha,
    required this.total,
  });

  factory Factura.fromJson(Map<String, dynamic> json) {
    final int parsedId = _parseInt(json['idFactura'] ?? json['id']);

    final int parsedIdPedido = _parseInt(json['idPedido'] ?? 0);

    final String fechaStr = (json['fecha'] ?? '').toString();
    final DateTime fecha = fechaStr.isNotEmpty ? DateTime.parse(fechaStr) : DateTime.now();

    final double total = _parseDouble(json['total'] ?? 0);

    final String? nro = json['nro']?.toString();

    return Factura(
      idFactura: parsedId,
      idPedido: parsedIdPedido,
      nro: nro,
      fecha: fecha,
      total: total,
    );
  }
}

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
