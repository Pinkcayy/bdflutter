import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/cliente.dart';
import '../../viewmodels/clientes_viewmodel.dart';

class ClienteFormView extends StatefulWidget {
  const ClienteFormView({super.key});

  @override
  State<ClienteFormView> createState() => _ClienteFormViewState();
}

class _ClienteFormViewState extends State<ClienteFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();

  int? _id;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is Cliente && _id == null) {
      _id = arg.idCliente;
      _nombreController.text = arg.nombre;
      _emailController.text = arg.email;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final vm = context.read<ClientesViewModel>();
    final ok = await vm.save(
      id: _id,
      nombre: _nombreController.text.trim(),
      email: _emailController.text.trim(),
    );

    if (!mounted) return;

    setState(() => _saving = false);

    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.error ?? 'No se pudo guardar el cliente'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _id != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Editar Cliente' : 'Nuevo Cliente'),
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
                  labelText: 'Nombre completo',
                  hintText: 'Ej: Juan Pérez',
                ),
                keyboardType: TextInputType.name,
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
                  final regex = RegExp(r'^[A-Za-zÁÉÍÓÚáéíóúñÑ\s]+$');
                  if (!regex.hasMatch(trimmed)) {
                    return 'Solo letras y espacios';
                  }
                  // Validar que no sean solo espacios
                  if (trimmed.split(' ').where((s) => s.isNotEmpty).isEmpty) {
                    return 'El nombre no puede ser solo espacios';
                  }
                  // Validar que tenga al menos un nombre (no solo apellidos)
                  final parts = trimmed.split(' ').where((s) => s.isNotEmpty).toList();
                  if (parts.length < 1) {
                    return 'Ingresa al menos un nombre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'Ej: juan123@gmail.com',
                  helperText: 'Solo @gmail.com permitido',
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                maxLength: 255,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El email es obligatorio';
                  }
                  final trimmed = value.trim().toLowerCase();
                  
                  // Validar que termine exactamente con @gmail.com
                  if (!trimmed.endsWith('@gmail.com')) {
                    return 'Solo se permiten emails @gmail.com';
                  }
                  
                  // Validar que solo haya un @
                  final atCount = trimmed.split('@').length - 1;
                  if (atCount != 1) {
                    return 'El email solo puede tener un @';
                  }
                  
                  // Extraer la parte antes de @gmail.com
                  final localPart = trimmed.replaceAll('@gmail.com', '');
                  
                  // Validar que la parte local no esté vacía
                  if (localPart.isEmpty) {
                    return 'Ingresa un nombre de usuario';
                  }
                  
                  // Validar que solo tenga letras y números antes de @gmail.com
                  final localPartRegex = RegExp(r'^[a-z0-9]+$');
                  if (!localPartRegex.hasMatch(localPart)) {
                    return 'Solo letras y números antes de @gmail.com';
                  }
                  
                  // Validar longitud mínima y máxima
                  if (localPart.length < 3) {
                    return 'Mínimo 3 caracteres antes de @gmail.com';
                  }
                  if (localPart.length > 30) {
                    return 'Máximo 30 caracteres antes de @gmail.com';
                  }
                  
                  // Validar que no tenga símbolos repetidos o inválidos
                  if (trimmed.contains('..') || 
                      trimmed.contains('@@') ||
                      trimmed.contains('--') ||
                      trimmed.contains('__')) {
                    return 'No se permiten símbolos repetidos';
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
