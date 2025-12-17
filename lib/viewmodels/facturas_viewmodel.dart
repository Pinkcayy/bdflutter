import 'package:flutter/foundation.dart';

import '../models/factura.dart';
import '../services/facturas_service.dart';

class FacturasViewModel extends ChangeNotifier {
  final FacturasService _service = FacturasService();

  List<Factura> _facturas = [];
  bool _loading = false;
  String? _error;

  List<Factura> get facturas => _facturas;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _setLoading(true);
    try {
      _facturas = await _service.list();
      _error = null;
    } catch (e) {
      _error = 'Error al cargar facturas: $e';
    } finally {
      _setLoading(false);
    }
  }

  bool existeFacturaParaPedido(int pedidoId) {
    return _facturas.any((f) => f.idPedido == pedidoId);
  }

  Future<bool> create(Map<String, dynamic> payload) async {
    try {
      _error = null;
      final created = await _service.create(payload);
      _facturas = [..._facturas, created];
      notifyListeners();
      return true;
    } catch (e) {
      // Mejorar mensaje de error para duplicados
      String errorMsg = 'Error al crear factura: $e';
      final errorStr = e.toString();
      if (errorStr.contains('duplicate key') || errorStr.contains('already exists')) {
        if (errorStr.contains('nro') || errorStr.contains('FAC')) {
          errorMsg = 'El número de factura ya existe. Usa otro número.';
        } else {
          errorMsg = 'Este pedido ya tiene una factura asociada.';
        }
      } else if (errorStr.contains('500')) {
        errorMsg = 'Error del servidor. Verifica que el número de factura no esté duplicado.';
      }
      _error = errorMsg;
      notifyListeners();
      return false;
    }
  }

  Future<bool> remove(int id) async {
    try {
      await _service.delete(id);
      _facturas = _facturas.where((f) => f.idFactura != id).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al eliminar factura: $e';
      notifyListeners();
      return false;
    }
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}
