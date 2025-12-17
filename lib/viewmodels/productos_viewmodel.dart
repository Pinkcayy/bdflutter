import 'package:flutter/foundation.dart';

import '../models/producto.dart';
import '../services/productos_service.dart';

class ProductosViewModel extends ChangeNotifier {
  final ProductosService _service = ProductosService();

  List<Producto> _productos = [];
  bool _loading = false;
  String? _error;

  List<Producto> get productos => _productos;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _setLoading(true);
    try {
      _productos = await _service.list();
      
      // Debug: verificar productos cargados
      if (kDebugMode) {
        debugPrint('🔵 ProductosViewModel.load - Productos cargados: ${_productos.length}');
        for (var i = 0; i < _productos.length; i++) {
          final p = _productos[i];
          debugPrint('   [$i] ID: ${p.idProd}, Nombre: ${p.nombre}');
          if (p.idProd <= 0) {
            debugPrint('      ⚠️⚠️⚠️ PRODUCTO CON ID INVÁLIDO EN ÍNDICE $i');
          }
        }
      }
      
      _error = null;
    } catch (e) {
      _error = 'Error al cargar productos: $e';
      if (kDebugMode) {
        debugPrint('❌ ProductosViewModel.load - Error: $e');
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> save({
    int? id,
    required String nombre,
    required double precio,
  }) async {
    try {
      if (id == null) {
        final created = await _service.create(
          Producto(idProd: 0, nombre: nombre, precio: precio),
        );
        _productos = [..._productos, created];
      } else {
        final updated = await _service.update(
          id,
          Producto(idProd: id, nombre: nombre, precio: precio),
        );
        _productos = _productos
            .map((p) => p.idProd == id ? updated : p)
            .toList();
      }
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> remove(int id) async {
    try {
      await _service.delete(id);
      _productos = _productos.where((p) => p.idProd != id).toList();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Producto? findById(int id) {
    try {
      return _productos.firstWhere((p) => p.idProd == id);
    } catch (_) {
      return null;
    }
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}


