import '../models/cliente.dart';
import 'api_service.dart';

class ClientesService {
  Future<List<Cliente>> list() async {
    final data = await ApiService.getJson('/clientes');

    List<dynamic> list = [];

    if (data is List) {
      list = data;
    } else if (data is Map<String, dynamic>) {
      if (data['data'] is List) {
        list = data['data'];
      } else if (data['content'] is List) {
        list = data['content'];
      }
    }

    return list
        .whereType<Map<String, dynamic>>() // cast seguro
        .map(Cliente.fromJson)
        .toList();
  }

  Future<Cliente> create(Cliente cliente) async {
    final data = await ApiService.postJson(
      '/clientes',
      cliente.toJson(),
    );

    final body = _extractBody(data);
    return Cliente.fromJson(body);
  }

  Future<Cliente> update(int id, Cliente cliente) async {
    final data = await ApiService.putJson(
      '/clientes/$id',
      cliente.toJson(),
    );

    final body = _extractBody(data);
    return Cliente.fromJson(body);
  }

  Future<void> delete(int id) async {
    await ApiService.delete('/clientes/$id');
  }

  /// Extrae el body real si viene envuelto en { data: ... }
  Map<String, dynamic> _extractBody(dynamic data) {
    if (data is Map<String, dynamic>) {
      if (data['data'] is Map<String, dynamic>) {
        return data['data'];
      }
      return data;
    }
    throw ApiException(
      statusCode: 0,
      message: 'Respuesta inesperada del servidor',
    );
  }
}
