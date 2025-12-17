import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/producto.dart';
import '../../viewmodels/productos_viewmodel.dart';

class ProductoFormView extends StatefulWidget {
  const ProductoFormView({super.key});

  @override
  State<ProductoFormView> createState() => _ProductoFormViewState();
}

class _ProductoFormViewState extends State<ProductoFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _precioController = TextEditingController();

  int? _id;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is Producto && _id == null) {
      _id = arg.idProd;
      _nombreController.text = arg.nombre;
      _precioController.text = arg.precio.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _precioController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<ProductosViewModel>();

    final precio = double.tryParse(_precioController.text.trim());
    if (precio == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Precio inválido')),
      );
      return;
    }

    setState(() => _saving = true);

    final ok = await vm.save(
      id: _id,
      nombre: _nombreController.text.trim(),
      precio: precio,
    );

    if (!mounted) return;

    setState(() => _saving = false);

    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.error ?? 'No se pudo guardar el producto')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _id != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Editar Producto' : 'Nuevo Producto'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'Ej: Laptop HP',
                ),
                textCapitalization: TextCapitalization.words,
                maxLength: 100,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nombre es obligatorio';
                  }
                  final trimmed = value.trim();
                  if (trimmed.length < 2) {
                    return 'Mínimo 2 caracteres';
                  }
                  if (trimmed.length > 100) {
                    return 'Máximo 100 caracteres';
                  }
                  // Validar que no sean solo espacios
                  if (trimmed.split(' ').where((s) => s.isNotEmpty).isEmpty) {
                    return 'El nombre no puede ser solo espacios';
                  }
                  // Validar que no sea solo números
                  final onlyNumbers = RegExp(r'^\d+$');
                  if (onlyNumbers.hasMatch(trimmed)) {
                    return 'No puede ser solo números';
                  }
                  // Validar que solo tenga letras, números y espacios
                  final validPattern = RegExp(r'^[A-Za-zÁÉÍÓÚáéíóúñÑ0-9\s]+$');
                  if (!validPattern.hasMatch(trimmed)) {
                    return 'Solo letras, números y espacios permitidos';
                  }
                  // Validar que no sea solo símbolos (debe tener al menos una letra o número)
                  final hasLetterOrNumber = RegExp(r'[A-Za-zÁÉÍÓÚáéíóúñÑ0-9]');
                  if (!hasLetterOrNumber.hasMatch(trimmed)) {
                    return 'Debe contener al menos una letra o número';
                  }
                  // Validar que no empiece o termine con espacios
                  if (value != trimmed) {
                    return 'No puede empezar o terminar con espacios';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _precioController,
                decoration: const InputDecoration(
                  labelText: 'Precio (Bs.)',
                  hintText: 'Ej: 1500.00',
                  prefixText: 'Bs. ',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El precio es obligatorio';
                  }
                  final trimmed = value.trim();
                  // Validar que no tenga espacios
                  if (trimmed.contains(' ')) {
                    return 'No puede contener espacios';
                  }
                  // Validar que no tenga múltiples puntos o comas
                  final dotCount = trimmed.split('.').length - 1;
                  if (dotCount > 1) {
                    return 'Solo puede tener un punto decimal';
                  }
                  final parsed = double.tryParse(trimmed);
                  if (parsed == null) {
                    return 'Ingresa un número válido';
                  }
                  if (parsed <= 0) {
                    return 'El precio debe ser mayor a 0';
                  }
                  if (parsed < 0.01) {
                    return 'Mínimo Bs. 0.01';
                  }
                  if (parsed > 999999.99) {
                    return 'Máximo Bs. 999,999.99';
                  }
                  // Validar máximo 2 decimales
                  final decimalParts = trimmed.split('.');
                  if (decimalParts.length == 2 && decimalParts[1].length > 2) {
                    return 'Máximo 2 decimales';
                  }
                  // Validar que no sea infinito o NaN
                  if (!parsed.isFinite) {
                    return 'Precio inválido';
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
                      : Text(isEdit ? 'Guardar cambios' : 'Crear'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
