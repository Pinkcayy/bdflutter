import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/cliente.dart';
import '../../models/producto.dart';
import '../../viewmodels/clientes_viewmodel.dart';
import '../../viewmodels/productos_viewmodel.dart';
import '../../viewmodels/pedidos_viewmodel.dart';

class PedidoFormView extends StatefulWidget {
  const PedidoFormView({super.key});

  @override
  State<PedidoFormView> createState() => _PedidoFormViewState();
}

class _PedidoFormViewState extends State<PedidoFormView> {
  final _formKey = GlobalKey<FormState>();
  final List<_PedidoItemRow> _items = [];

  Cliente? _selectedCliente;
  bool _saving = false;

  @override
  void initState() {
    super.initState();

    final clientesVm = context.read<ClientesViewModel>();
    final productosVm = context.read<ProductosViewModel>();

    if (clientesVm.clientes.isEmpty) {
      clientesVm.load();
    }
    if (productosVm.productos.isEmpty) {
      productosVm.load();
    }

    _items.add(_PedidoItemRow());
  }

  @override
  void dispose() {
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> buildPedidoPayload() {
    // Validar cliente
    if (_selectedCliente == null || _selectedCliente!.idCliente <= 0) {
      throw Exception('Cliente no válido');
    }

    // Tomar items válidos: producto seleccionado + cantidad
    final validItems = _items
        .where((e) => e.producto != null && e.cantidadController.text.trim().isNotEmpty)
        .toList();

    if (validItems.isEmpty) {
      throw Exception('Agrega al menos un producto al pedido');
    }

    final productosPayload = <Map<String, dynamic>>[];

    for (final item in validItems) {
      final cantidad = int.tryParse(item.cantidadController.text.trim()) ?? 0;
      if (cantidad < 1) continue;

      final prod = item.producto!;
      
      // Validar ID del producto
      if (prod.idProd <= 0) {
        if (kDebugMode) {
          debugPrint('⚠️ Producto sin ID válido: ${prod.nombre}, ID: ${prod.idProd}');
        }
        throw Exception('Producto "${prod.nombre}" sin ID válido');
      }

      if (kDebugMode) {
        debugPrint('✅ Producto seleccionado - ID: ${prod.idProd}, Nombre: ${prod.nombre}, Cantidad: $cantidad');
      }

      // El backend espera 'idProd' según la estructura real
      productosPayload.add({
        'idProd': prod.idProd,
        'cantidad': cantidad,
      });
      
      if (kDebugMode) {
        debugPrint('📝 Item agregado: {idProd: ${prod.idProd}, cantidad: $cantidad}');
      }
    }

    if (productosPayload.isEmpty) {
      throw Exception('Agrega al menos un producto válido');
    }

    // Fecha LocalDateTime (00:00:00)
    final now = DateTime.now();
    final soloFecha = DateTime(now.year, now.month, now.day);
    final fecha = soloFecha.toIso8601String().split('.').first;

    final payload = {
      'idCliente': _selectedCliente!.idCliente,
      'fecha': fecha,
      'productos': productosPayload,
    };

    if (kDebugMode) {
      debugPrint('📦 Payload completo del pedido:');
      debugPrint('   idCliente: ${payload['idCliente']}');
      debugPrint('   fecha: ${payload['fecha']}');
      debugPrint('   productos: ${payload['productos']}');
      debugPrint('   Total de productos en payload: ${productosPayload.length}');
      for (var i = 0; i < productosPayload.length; i++) {
        final item = productosPayload[i];
        debugPrint('   Producto $i: idProd=${item['idProd']}, cantidad=${item['cantidad']}');
        if (item['idProd'] == null || item['idProd'] == 0) {
          debugPrint('      ⚠️⚠️⚠️ ERROR: idProd es null o 0');
        }
      }
    }

    return payload;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCliente == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un cliente')),
      );
      return;
    }

    // Validar cliente ID
    if (_selectedCliente!.idCliente <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cliente sin ID válido')),
      );
      return;
    }

    // Validar productos antes de construir payload
    final validItems = _items
        .where((e) => e.producto != null && e.cantidadController.text.trim().isNotEmpty)
        .toList();

    if (validItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agrega al menos un producto al pedido')),
      );
      return;
    }

    // Validar cada producto y cantidad
    for (var i = 0; i < validItems.length; i++) {
      final item = validItems[i];
      final cantidad = int.tryParse(item.cantidadController.text.trim()) ?? 0;
      
      if (cantidad < 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Producto ${i + 1}: cantidad debe ser mayor a 0')),
        );
        return;
      }
      
      if (cantidad > 9999) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Producto ${i + 1}: cantidad máxima es 9999')),
        );
        return;
      }

      final prod = item.producto!;
      
      if (prod.idProd <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Producto "${prod.nombre}" sin ID válido')),
        );
        if (kDebugMode) {
          debugPrint('⚠️ Producto sin ID válido detectado: ${prod.nombre}');
        }
        return;
      }
      
      if (prod.precio <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Producto "${prod.nombre}" tiene precio inválido')),
        );
        return;
      }
    }
    
    // Validar que haya al menos un producto válido
    if (validItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agrega al menos un producto válido')),
      );
      return;
    }
    
    // Validar que no haya productos duplicados
    final productosIds = validItems.map((item) => item.producto!.idProd).toSet();
    if (productosIds.length != validItems.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No puedes agregar el mismo producto dos veces')),
      );
      return;
    }
    
    // Validar que el total sea mayor a 0
    final totalCalculado = _calcularTotal();
    if (totalCalculado <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El total del pedido debe ser mayor a 0')),
      );
      return;
    }
    
    // Validar que el total no sea excesivo (prevención de errores)
    if (totalCalculado > 9999999.99) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El total es demasiado alto (máx. Bs. 9,999,999.99)')),
      );
      return;
    }

    Map<String, dynamic> payload;
    try {
      payload = buildPedidoPayload();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
      return;
    }

    setState(() => _saving = true);

    final vm = context.read<PedidosViewModel>();
    final ok = await vm.create(payload);

    if (!mounted) return;
    setState(() => _saving = false);

    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.error ?? 'No se pudo crear el pedido')),
      );
    }
  }

  double _calcularTotal() {
    double total = 0.0;
    for (final item in _items) {
      if (item.producto != null) {
        final cantidad = int.tryParse(item.cantidadController.text.trim()) ?? 0;
        if (cantidad > 0) {
          total += item.producto!.precio * cantidad;
        }
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final clientesVm = context.watch<ClientesViewModel>();
    final productosVm = context.watch<ProductosViewModel>();

    final clientes = clientesVm.clientes;
    final productos = productosVm.productos;

    // Debug: verificar productos cargados
    if (kDebugMode && productos.isNotEmpty) {
      debugPrint('📋 Productos disponibles en el formulario: ${productos.length}');
      for (final p in productos.take(5)) {
        debugPrint('   - ${p.nombre}: ID=${p.idProd}, Precio=${p.precio}');
        if (p.idProd <= 0) {
          debugPrint('      ⚠️⚠️⚠️ PRODUCTO CON ID INVÁLIDO: ${p.nombre}');
        }
      }
    }

    // Filtrar productos con ID válido para el dropdown
    final productosValidos = productos.where((p) => p.idProd > 0).toList();
    
    if (kDebugMode && productosValidos.length != productos.length) {
      debugPrint('⚠️ Se filtraron ${productos.length - productosValidos.length} productos con ID inválido');
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Pedido'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<Cliente>(
                value: _selectedCliente,
                decoration: const InputDecoration(labelText: 'Cliente'),
                isExpanded: true,
                items: clientes
                    .map(
                      (c) => DropdownMenuItem(
                    value: c,
                    child: Text('${c.nombre} (${c.email})'),
                  ),
                )
                    .toList(),
                onChanged: clientes.isEmpty
                    ? null
                    : (value) => setState(() => _selectedCliente = value),
                validator: (value) {
                  if (value == null) return 'El cliente es obligatorio';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Productos',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              ..._items.map((row) {
                // Evitar duplicados: bloquear productos ya usados en otras filas
                final usedProducts = _items
                    .where((r) => r != row && r.producto != null)
                    .map((r) => r.producto?.idProd ?? 0)
                    .where((id) => id > 0)
                    .toSet();

                final availableProducts = productosValidos
                    .where((p) => !usedProducts.contains(p.idProd))
                    .toList();

                final Producto? currentValue = (row.producto != null &&
                    availableProducts.any((p) => p.idProd == row.producto!.idProd))
                    ? row.producto
                    : null;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<Producto>(
                          value: currentValue,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Producto'),
                          items: availableProducts
                              .map(
                                (p) => DropdownMenuItem(
                              value: p,
                              child: Text(p.nombre),
                            ),
                          )
                              .toList(),
                          onChanged: productos.isEmpty
                              ? null
                              : (value) {
                            if (value != null) {
                              if (kDebugMode) {
                                debugPrint('🔵 Producto seleccionado en dropdown:');
                                debugPrint('   ID: ${value.idProd} (tipo: ${value.idProd.runtimeType})');
                                debugPrint('   Nombre: ${value.nombre}');
                                debugPrint('   Precio: ${value.precio}');
                                debugPrint('   Objeto completo: $value');
                                if (value.idProd <= 0) {
                                  debugPrint('   ⚠️⚠️⚠️ ADVERTENCIA: ID es ${value.idProd} (inválido)');
                                  debugPrint('   ⚠️ Este producto NO debería estar en el dropdown');
                                }
                              }
                            }
                            setState(() {
                              row.producto = value;
                            }); // Recalcular total
                          },
                          validator: (value) {
                            if (value == null) return 'Requerido';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: row.cantidadController,
                          decoration: const InputDecoration(labelText: 'Cantidad'),
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}), // Recalcular total
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'La cantidad es obligatoria';
                            }
                            final trimmed = value.trim();
                            // Validar que no tenga espacios en medio
                            if (trimmed.contains(' ')) {
                              return 'No puede contener espacios';
                            }
                            // Validar que no empiece con 0 (excepto si es solo "0")
                            if (trimmed.length > 1 && trimmed.startsWith('0')) {
                              return 'No puede empezar con 0';
                            }
                            final parsed = int.tryParse(trimmed);
                            if (parsed == null) {
                              return 'Debe ser un número válido';
                            }
                            if (parsed < 1) {
                              return 'Debe ser mayor a 0';
                            }
                            if (parsed > 9999) {
                              return 'Máximo 9999 unidades';
                            }
                            return null;
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: _items.length == 1
                            ? null
                            : () {
                          setState(() {
                            row.dispose();
                            _items.remove(row);
                          });
                        },
                      ),
                    ],
                  ),
                );
              }).toList(),

              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _items.add(_PedidoItemRow());
                    });
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar producto'),
                ),
              ),

              const SizedBox(height: 16),
              // Mostrar total en tiempo real
              Builder(
                builder: (context) {
                  final total = _calcularTotal();
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total del Pedido:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Bs. ${total.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        if (total > 0) ...[
                          const SizedBox(height: 8),
                          const Divider(),
                          const SizedBox(height: 8),
                          ..._items.where((item) => item.producto != null).map((item) {
                            final cantidad = int.tryParse(item.cantidadController.text.trim()) ?? 0;
                            if (cantidad <= 0) return const SizedBox.shrink();
                            final subtotal = item.producto!.precio * cantidad;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${item.producto!.nombre} x $cantidad',
                                      style: const TextStyle(fontSize: 12),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    'Bs. ${subtotal.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text('Guardar pedido'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PedidoItemRow {
  Producto? producto;
  final TextEditingController cantidadController = TextEditingController();

  void dispose() {
    cantidadController.dispose();
  }
}
