import 'package:flutter/foundation.dart';

import '../models/cliente.dart';
import '../services/clientes_service.dart';

class ClientesViewModel extends ChangeNotifier {
  final ClientesService _service = ClientesService();

  List<Cliente> _clientes = [];
  bool _loading = false;
  String? _error;

  List<Cliente> get clientes => _clientes;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _setLoading(true);
    try {
      _clientes = await _service.list();
      _error = null;
    } catch (e) {
      _error = 'Error al cargar clientes: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> save({int? id, required String nombre, required String email}) async {
    try {
      if (id == null) {
        final created = await _service.create(
          Cliente(idCliente: 0, nombre: nombre, email: email),
        );
        _clientes = [..._clientes, created];
      } else {
        final updated = await _service.update(
          id,
          Cliente(idCliente: id, nombre: nombre, email: email),
        );
        _clientes = _clientes
            .map((c) => c.idCliente == id ? updated : c)
            .toList();
      }
      notifyListeners();
      return true;
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('duplicate key value') || msg.contains('already exists')) {
        _error = 'El email ya existe. Usa otro email.';
      } else {
        _error = 'Error al guardar cliente: $e';
      }
      return false;
    }
  }

  Future<bool> remove(int id) async {
    try {
      await _service.delete(id);
      _clientes = _clientes.where((c) => c.idCliente != id).toList();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Cliente? findById(int id) {
    try {
      return _clientes.firstWhere((c) => c.idCliente == id);
    } catch (_) {
      return null;
    }
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}


