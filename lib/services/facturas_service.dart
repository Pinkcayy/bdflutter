import '../models/factura.dart';
import 'api_service.dart';

class FacturasService {
  Future<List<Factura>> list() async {
    final data = await ApiService.getJson('/facturas');

    final list = _extractList(data);

    return list
        .whereType<Map<String, dynamic>>() // cast seguro
        .map(Factura.fromJson)
        .toList();
  }

  Future<Factura> create(Map<String, dynamic> payload) async {
    final data = await ApiService.postJson('/facturas', payload);

    final body = _extractBody(data);
    return Factura.fromJson(body);
  }

  Future<void> delete(int id) async {
    await ApiService.delete('/facturas/$id');
  }

  /// Extrae lista si viene como [] o envuelta en { data: [] } / { content: [] }
  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;

    if (data is Map<String, dynamic>) {
      final d = data['data'];
      if (d is List) return d;

      final c = data['content'];
      if (c is List) return c;
    }

    return const [];
  }

  /// Extrae body si viene envuelto en { data: {...} }
  Map<String, dynamic> _extractBody(dynamic data) {
    if (data is Map<String, dynamic>) {
      final d = data['data'];
      if (d is Map<String, dynamic>) return d;
      return data;
    }

    throw ApiException(
      statusCode: 0,
      message: 'Respuesta inesperada del servidor',
    );
  }
}
