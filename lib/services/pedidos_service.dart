import 'package:flutter/foundation.dart';

import '../models/pedido.dart';
import 'api_service.dart';

class PedidosService {
  /// LISTAR PEDIDOS
  Future<List<Pedido>> list() async {
    final data = await ApiService.getJson('/pedidos');

    final list = _extractList(data);

    return list
        .whereType<Map<String, dynamic>>() // cast seguro
        .map(Pedido.fromJson)
        .toList();
  }

  /// OBTENER PEDIDO POR ID (CLAVE para facturas)
  Future<Pedido> getById(int id) async {
    final data = await ApiService.getJson('/pedidos/$id');

    final body = _extractBody(data);
    return Pedido.fromJson(body);
  }

  /// CREAR PEDIDO
  Future<Pedido> create(Map<String, dynamic> payload) async {
    // Debug del payload antes de enviar
    if (kDebugMode) {
      debugPrint('🚀 PedidosService.create - Enviando payload:');
      debugPrint('   idCliente: ${payload['idCliente']}');
      debugPrint('   fecha: ${payload['fecha']}');
      if (payload['productos'] is List) {
        final productos = payload['productos'] as List;
        debugPrint('   productos (${productos.length} items):');
        for (var i = 0; i < productos.length; i++) {
          final item = productos[i] as Map<String, dynamic>;
          debugPrint('      [$i] idProducto: ${item['idProducto']}, cantidad: ${item['cantidad']}');
          if (item['idProducto'] == null || item['idProducto'] == 0) {
            debugPrint('         ⚠️⚠️⚠️ ERROR: idProducto es null o 0');
          }
        }
      }
    }
    
    final data = await ApiService.postJson('/pedidos', payload);

    final body = _extractBody(data);
    return Pedido.fromJson(body);
  }

  /// ELIMINAR PEDIDO
  Future<void> delete(int id) async {
    await ApiService.delete('/pedidos/$id');
  }

  // ================= HELPERS =================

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
