import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pedido.dart';
import '../../models/factura.dart';
import '../../viewmodels/facturas_viewmodel.dart';
import '../../viewmodels/pedidos_viewmodel.dart';

class FacturaFormView extends StatefulWidget {
  const FacturaFormView({super.key});

  @override
  State<FacturaFormView> createState() => _FacturaFormViewState();
}

class _FacturaFormViewState extends State<FacturaFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nroController = TextEditingController();

  Pedido? _selectedPedido;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final pedidosVm = context.read<PedidosViewModel>();
    final facturasVm = context.read<FacturasViewModel>();

    if (pedidosVm.pedidos.isEmpty) {
      pedidosVm.load();
    }
    if (facturasVm.facturas.isEmpty) {
      facturasVm.load().then((_) {
        _actualizarNumeroFactura();
      });
    } else {
      _actualizarNumeroFactura();
    }
  }

  void _actualizarNumeroFactura() {
    final facturasVm = context.read<FacturasViewModel>();
    final siguienteNumero = _obtenerSiguienteNumeroFactura(facturasVm.facturas);
    _nroController.text = siguienteNumero;
  }

  String _obtenerSiguienteNumeroFactura(List<Factura> facturas) {
    int maxNumero = 0;

    // Extraer números de facturas existentes
    for (final factura in facturas) {
      if (factura.nro != null && factura.nro!.isNotEmpty) {
        // Intentar extraer el número del formato "FAC-000001" o solo "000001"
        final nro = factura.nro!;
        
        // Si tiene formato "FAC-000001", extraer el número
        if (nro.contains('-')) {
          final partes = nro.split('-');
          if (partes.length > 1) {
            final numeroStr = partes.last.trim();
            final numero = int.tryParse(numeroStr);
            if (numero != null && numero > maxNumero) {
              maxNumero = numero;
            }
          }
        } else {
          // Si es solo un número, intentar parsearlo directamente
          final numero = int.tryParse(nro);
          if (numero != null && numero > maxNumero) {
            maxNumero = numero;
          }
        }
      }
    }

    // Incrementar y formatear con padding de 6 dígitos
    final siguienteNumero = maxNumero + 1;
    return 'FAC-${siguienteNumero.toString().padLeft(6, '0')}';
  }

  @override
  void dispose() {
    _nroController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPedido == null) return;

    final facturasVm = context.read<FacturasViewModel>();
    final pedidosVm = context.read<PedidosViewModel>();

    // ✅ Validar que el pedido tenga un total válido
    if (_selectedPedido!.total <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El pedido seleccionado no tiene un total válido')),
      );
      return;
    }
    
    // Advertencia si ya tiene factura (pero permitir crear otra si el usuario quiere)
    if (facturasVm.existeFacturaParaPedido(_selectedPedido!.idPedido)) {
      final confirmar = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Pedido ya facturado'),
          content: const Text(
            'Este pedido ya tiene una factura asociada. '
            '¿Deseas crear otra factura para este pedido?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Continuar'),
            ),
          ],
        ),
      );
      
      if (confirmar != true) {
        setState(() => _saving = false);
        return;
      }
    }

    setState(() => _saving = true);

    // ✅ Traer pedido actualizado (total real)
    Pedido? pedidoActualizado;
    try {
      pedidoActualizado = await pedidosVm.getById(_selectedPedido!.idPedido);
    } catch (_) {
      pedidoActualizado = null;
    }
    final pedidoUsado = pedidoActualizado ?? _selectedPedido!;

    // ✅ Fecha LocalDateTime "yyyy-MM-ddTHH:mm:ss"
    final now = DateTime.now();
    final soloFecha = DateTime(now.year, now.month, now.day);
    final fecha = soloFecha.toIso8601String().split('.').first;

    final payload = <String, dynamic>{
      'idPedido': pedidoUsado.idPedido,
      'fecha': fecha,
      'total': pedidoUsado.total,
    };

    // El número de factura siempre se envía (generado automáticamente)
    final nro = _nroController.text.trim();
    if (nro.isEmpty) {
      // Si por alguna razón está vacío, generar uno nuevo
      final siguienteNumero = _obtenerSiguienteNumeroFactura(facturasVm.facturas);
      _nroController.text = siguienteNumero;
      payload['nro'] = siguienteNumero;
    } else {
      // Validar que el número de factura no esté duplicado
      final facturaExistente = facturasVm.facturas.firstWhere(
        (f) => f.nro != null && f.nro!.toLowerCase() == nro.toLowerCase(),
        orElse: () => Factura(
          idFactura: 0,
          idPedido: 0,
          nro: null,
          fecha: DateTime.now(),
          total: 0,
        ),
      );
      
      if (facturaExistente.idFactura > 0) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('El número de factura "$nro" ya existe')),
        );
        setState(() => _saving = false);
        return;
      }
      
      payload['nro'] = nro;
    }

    final ok = await facturasVm.create(payload);

    if (!mounted) return;
    setState(() => _saving = false);

    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(facturasVm.error ?? 'No se pudo crear la factura')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pedidosVm = context.watch<PedidosViewModel>();
    final facturasVm = context.watch<FacturasViewModel>();

    // Actualizar número de factura cuando cambien las facturas
    if (facturasVm.facturas.isNotEmpty && _nroController.text.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _actualizarNumeroFactura();
      });
    }

    // Mostrar TODOS los pedidos (no filtrar por factura)
    final pedidosDisponibles = pedidosVm.pedidos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Factura'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<Pedido>(
                initialValue: _selectedPedido,
                decoration: const InputDecoration(labelText: 'Pedido'),
                isExpanded: true,
                items: pedidosDisponibles
                    .map(
                      (p) {
                        final tieneFactura = facturasVm.existeFacturaParaPedido(p.idPedido);
                        return DropdownMenuItem(
                          value: p,
                          child: Text(
                            'Pedido #${p.idPedido} - ${p.nombreCliente} - Bs. ${p.total.toStringAsFixed(2)}${tieneFactura ? ' (Ya facturado)' : ''}',
                          ),
                        );
                      },
                    )
                    .toList(),
                onChanged: pedidosDisponibles.isEmpty
                    ? null
                    : (value) => setState(() => _selectedPedido = value),
                validator: (value) {
                  if (value == null) return 'El pedido es obligatorio';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nroController,
                decoration: const InputDecoration(
                  labelText: 'Nro Factura',
                  hintText: 'Ej: FAC-000001',
                  helperText: 'Se genera automáticamente',
                ),
                keyboardType: TextInputType.text,
                maxLength: 20,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final trimmed = value.trim();
                  if (trimmed.length < 1) {
                    return 'Mínimo 1 carácter';
                  }
                  if (trimmed.length > 20) {
                    return 'Máximo 20 caracteres';
                  }
                  // Validar que no tenga espacios
                  if (trimmed.contains(' ')) {
                    return 'No puede contener espacios';
                  }
                  // Permitir alfanumérico con guiones y puntos
                  final validPattern = RegExp(r'^[A-Za-z0-9\-\.]+$');
                  if (!validPattern.hasMatch(trimmed)) {
                    return 'Solo letras, números, guiones y puntos';
                  }
                  // Validar que no empiece o termine con guión o punto
                  if (trimmed.startsWith('-') || trimmed.startsWith('.') ||
                      trimmed.endsWith('-') || trimmed.endsWith('.')) {
                    return 'No puede empezar o terminar con guión o punto';
                  }
                  return null;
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
                      : const Text('Guardar factura'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
