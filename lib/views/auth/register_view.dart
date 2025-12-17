import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _role = 'VENDEDOR';

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthViewModel>();

    final ok = await auth.register(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      role: _role,
    );

    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registro exitoso, inicia sesión.')),
      );
      Navigator.of(context).pushReplacementNamed('/login');
    } else {
      final msg = auth.errorMessage ?? 'No se pudo registrar. Intenta otra vez.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Crear cuenta',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Regístrate para usar SalesMaster',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _firstNameController,
                            decoration: const InputDecoration(
                              labelText: 'Nombre',
                              hintText: 'Ej: Juan',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            textCapitalization: TextCapitalization.words,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'El nombre es obligatorio';
                              }
                              final regex = RegExp(r'^[A-Za-zÁÉÍÓÚáéíóúñÑ ]+$');
                              if (!regex.hasMatch(value.trim())) {
                                return 'Solo letras y espacios';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _lastNameController,
                            decoration: const InputDecoration(
                              labelText: 'Apellido',
                              hintText: 'Ej: Pérez',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            textCapitalization: TextCapitalization.words,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'El apellido es obligatorio';
                              }
                              final regex = RegExp(r'^[A-Za-zÁÉÍÓÚáéíóúñÑ ]+$');
                              if (!regex.hasMatch(value.trim())) {
                                return 'Solo letras y espacios';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              hintText: 'Ej: juan123@gmail.com',
                              prefixIcon: Icon(Icons.email_outlined),
                              helperText: 'Solo @gmail.com permitido',
                            ),
                            textInputAction: TextInputAction.next,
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
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Contraseña',
                              hintText: 'Ej: MiPass123',
                              prefixIcon: Icon(Icons.lock_outline),
                              helperText: 'Mínimo 6 caracteres, letras y números',
                            ),
                            textInputAction: TextInputAction.done,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'La contraseña es obligatoria';
                              }
                              final password = value.trim();
                              if (password.length < 6 || password.length > 32) {
                                return 'Entre 6 y 32 caracteres';
                              }
                              final regex = RegExp(r'^(?=.*[A-Za-z])(?=.*\d)');
                              if (!regex.hasMatch(password)) {
                                return 'Debe tener letras y números';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: _role,
                            decoration: const InputDecoration(
                              labelText: 'Rol',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'VENDEDOR',
                                child: Text('Vendedor'),
                              ),
                              DropdownMenuItem(
                                value: 'ADMIN',
                                child: Text('Admin'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => _role = value);
                            },
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: auth.isLoading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: auth.isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Registrarse'),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context)
                                  .pushReplacementNamed('/login');
                            },
                            child: const Text('¿Ya tienes cuenta? Inicia sesión'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


