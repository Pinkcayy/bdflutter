import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/clientes_viewmodel.dart';
import 'viewmodels/productos_viewmodel.dart';
import 'viewmodels/pedidos_viewmodel.dart';
import 'viewmodels/facturas_viewmodel.dart';
import 'views/auth/login_view.dart';
import 'views/auth/register_view.dart';
import 'views/dashboard/dashboard_view.dart';
import 'views/clientes/clientes_list_view.dart';
import 'views/clientes/cliente_form_view.dart';
import 'views/productos/productos_list_view.dart';
import 'views/productos/producto_form_view.dart';
import 'views/pedidos/pedidos_list_view.dart';
import 'views/pedidos/pedido_form_view.dart';
import 'views/facturas/facturas_list_view.dart';
import 'views/facturas/factura_form_view.dart';

void main() {
  runApp(const SalesMasterApp());
}

class SalesMasterApp extends StatelessWidget {
  const SalesMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => ClientesViewModel()),
        ChangeNotifierProvider(create: (_) => ProductosViewModel()),
        ChangeNotifierProvider(create: (_) => PedidosViewModel()),
        ChangeNotifierProvider(create: (_) => FacturasViewModel()),
      ],
      child: Consumer<AuthViewModel>(
        builder: (context, auth, _) {
          return MaterialApp(
            title: 'SalesMaster',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
              useMaterial3: true,
            ),
            initialRoute: auth.isAuthenticated ? '/dashboard' : '/login',
            routes: {
              '/login': (_) => const LoginView(),
              '/register': (_) => const RegisterView(),
              '/dashboard': (_) => const DashboardView(),
              '/clientes': (_) => const ClientesListView(),
              '/clientes/add': (_) => const ClienteFormView(),
              '/productos': (_) => const ProductosListView(),
              '/productos/add': (_) => const ProductoFormView(),
              '/pedidos': (_) => const PedidosListView(),
              '/pedidos/add': (_) => const PedidoFormView(),
              '/facturas': (_) => const FacturasListView(),
              '/facturas/add': (_) => const FacturaFormView(),
            },
          );
        },
      ),
    );
  }
}


