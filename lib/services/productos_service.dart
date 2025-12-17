import 'package:flutter/foundation.dart';

import '../models/producto.dart';
import 'api_service.dart';

class ProductosService {
  Future<List<Producto>> list() async {
    final data = await ApiService.getJson('/productos');

    // Debug: ver la respuesta RAW completa
    if (kDebugMode) {
      debugPrint('🔵 ProductosService.list - Respuesta RAW del API:');
      debugPrint('   Tipo: ${data.runtimeType}');
      debugPrint('   Contenido: $data');
    }

    final list = _extractList(data);

    if (kDebugMode) {
      debugPrint('🔵 ProductosService.list - Lista extraída:');
      debugPrint('   Cantidad: ${list.length}');
      if (list.isNotEmpty) {
        debugPrint('   Primer item tipo: ${list[0].runtimeType}');
        debugPrint('   Primer item: ${list[0]}');
      }
    }

    final productos = list
        .whereType<Map<String, dynamic>>() // cast seguro
        .map(Producto.fromJson)
        .toList();

    if (kDebugMode) {
      debugPrint('🔵 ProductosService.list - Productos parseados: ${productos.length}');
      for (final p in productos.take(10)) {
        debugPrint('   - ID: ${p.idProd}, Nombre: ${p.nombre}, Precio: ${p.precio}');
        if (p.idProd <= 0) {
          debugPrint('      ⚠️⚠️⚠️ PRODUCTO CON ID INVÁLIDO');
        }
      }
    }

    return productos;
  }

  Future<Producto> create(Producto producto) async {
    final data = await ApiService.postJson('/productos', producto.toJson());

    if (kDebugMode) {
      debugPrint('🔵 ProductosService.create - Respuesta del POST:');
      debugPrint('   Tipo: ${data.runtimeType}');
      debugPrint('   Contenido: $data');
    }

    final body = _extractBody(data);
    
    if (kDebugMode) {
      debugPrint('🔵 ProductosService.create - Body extraído:');
      debugPrint('   $body');
    }
    
    final productoCreado = Producto.fromJson(body);
    
    if (kDebugMode) {
      debugPrint('🔵 ProductosService.create - Producto parseado:');
      debugPrint('   ID: ${productoCreado.idProd}');
      debugPrint('   Nombre: ${productoCreado.nombre}');
    }
    
    return productoCreado;
  }

  Future<Producto> update(int id, Producto producto) async {
    final data = await ApiService.putJson(
      '/productos/$id',
      producto.toJson(),
    );

    final body = _extractBody(data);
    return Producto.fromJson(body);
  }

  Future<void> delete(int id) async {
    await ApiService.delete('/productos/$id');
  }

  // ================= HELPERS =================

  List<dynamic> _extractList(dynamic data) {
    if (data is List) {
      if (kDebugMode) {
        debugPrint('🔵 _extractList - Data es una List directa: ${data.length} items');
      }
      return data;
    }

    if (data is Map<String, dynamic>) {
      if (kDebugMode) {
        debugPrint('🔵 _extractList - Data es un Map, claves: ${data.keys.toList()}');
      }
      
      // Buscar en campos comunes
      final d = data['data'];
      if (d is List) {
        if (kDebugMode) {
          debugPrint('🔵 _extractList - Lista encontrada en "data": ${d.length} items');
        }
        return d;
      }

      final c = data['content'];
      if (c is List) {
        if (kDebugMode) {
          debugPrint('🔵 _extractList - Lista encontrada en "content": ${c.length} items');
        }
        return c;
      }
      
      // Buscar cualquier campo que sea una lista
      for (final key in data.keys) {
        final value = data[key];
        if (value is List) {
          if (kDebugMode) {
            debugPrint('🔵 _extractList - Lista encontrada en "$key": ${value.length} items');
          }
          return value;
        }
      }
      
      if (kDebugMode) {
        debugPrint('⚠️ _extractList - No se encontró ninguna lista en el Map');
      }
    }

    if (kDebugMode) {
      debugPrint('⚠️ _extractList - Tipo de data no reconocido: ${data.runtimeType}');
    }
    
    return const [];
  }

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
