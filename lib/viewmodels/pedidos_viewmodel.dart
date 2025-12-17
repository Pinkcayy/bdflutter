import 'package:flutter/foundation.dart';

import '../models/pedido.dart';
import '../models/factura.dart';
import '../services/pedidos_service.dart';
import 'facturas_viewmodel.dart';

class PedidosViewModel extends ChangeNotifier {
  final PedidosService _service = PedidosService();

  List<Pedido> _pedidos = [];
  bool _loading = false;
  String? _error;

  List<Pedido> get pedidos => _pedidos;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _setLoading(true);
    try {
      _pedidos = await _service.list();
      _error = null;
    } catch (e) {
      _error = 'Error al cargar pedidos: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> create(Map<String, dynamic> payload) async {
    try {
      _error = null;
      final created = await _service.create(payload);
      _pedidos = [..._pedidos, created];
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al crear pedido: $e';
      notifyListeners();
      return false;
    }
  }

  /// ✅ Útil para generar factura con total real (si ya agregaste getById en service)
  Future<Pedido?> getById(int id) async {
    try {
      _error = null;
      final pedido = await _service.getById(id);
      return pedido;
    } catch (e) {
      _error = 'Error al obtener pedido: $e';
      notifyListeners();
      return null;
    }
  }

  Future<bool> remove(int id, {FacturasViewModel? facturasVm}) async {
    try {
      _error = null;
      
      // Si hay factura asociada, eliminarla primero
      if (facturasVm != null) {
        final facturaAsociada = facturasVm.facturas.firstWhere(
          (f) => f.idPedido == id,
          orElse: () => Factura(
            idFactura: 0,
            idPedido: 0,
            nro: null,
            fecha: DateTime.now(),
            total: 0,
          ),
        );
        
        if (facturaAsociada.idFactura > 0) {
          if (kDebugMode) {
            debugPrint('🗑️ Eliminando factura asociada: ${facturaAsociada.idFactura}');
          }
          try {
            await facturasVm.remove(facturaAsociada.idFactura);
          } catch (e) {
            if (kDebugMode) {
              debugPrint('⚠️ Error al eliminar factura asociada: $e');
            }
            // Continuar con la eliminación del pedido aunque falle la factura
          }
        }
      }
      
      await _service.delete(id);
      _pedidos = _pedidos.where((p) => p.idPedido != id).toList();
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error al eliminar pedido: $e');
      }
      // Extraer mensaje de error más amigable
      String errorMsg = 'Error al eliminar pedido';
      if (e.toString().contains('404')) {
        errorMsg = 'El pedido no existe';
      } else if (e.toString().contains('403') || e.toString().contains('401')) {
        errorMsg = 'No tienes permiso para eliminar este pedido';
      } else if (e.toString().contains('500')) {
        errorMsg = 'Error del servidor al eliminar el pedido';
      } else {
        errorMsg = 'Error al eliminar pedido: ${e.toString().replaceFirst('ApiException(', '').replaceFirst(')', '')}';
      }
      _error = errorMsg;
      notifyListeners();
      return false;
    }
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}
