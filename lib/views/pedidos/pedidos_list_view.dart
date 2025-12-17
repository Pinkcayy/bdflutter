import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pedido.dart';
import '../../viewmodels/pedidos_viewmodel.dart';
import '../../viewmodels/facturas_viewmodel.dart';

class PedidosListView extends StatefulWidget {
  const PedidosListView({super.key});

  @override
  State<PedidosListView> createState() => _PedidosListViewState();
}

class _PedidosListViewState extends State<PedidosListView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<PedidosViewModel>().load());
  }

  Future<void> _openForm() async {
    final result = await Navigator.of(context).pushNamed('/pedidos/add');
    if (result == true && mounted) {
      context.read<PedidosViewModel>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PedidosViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pedidos'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        child: const Icon(Icons.add),
      ),
      body: vm.loading
          ? const Center(child: CircularProgressIndicator())
          : vm.error != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(vm.error!, textAlign: TextAlign.center),
        ),
      )
          : RefreshIndicator(
        onRefresh: vm.load,
        child: vm.pedidos.isEmpty
            ? ListView(
          children: const [
            SizedBox(height: 80),
            Center(child: Text('No hay pedidos registrados')),
          ],
        )
            : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: vm.pedidos.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final Pedido p = vm.pedidos[index];
            final fecha = p.fecha.toLocal().toIso8601String().substring(0, 10);

            return ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text(p.nombreCliente),
              subtitle: Text('$fecha - Bs. ${p.total.toStringAsFixed(2)}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Eliminar pedido'),
                      content: const Text('¿Seguro que deseas eliminar este pedido?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancelar'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Eliminar'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    // Obtener FacturasViewModel para eliminación en cascada
                    final facturasVm = context.read<FacturasViewModel>();
                    
                    // Mostrar diálogo de confirmación si tiene factura
                    final tieneFactura = facturasVm.existeFacturaParaPedido(p.idPedido);
                    if (tieneFactura) {
                      final confirmCascada = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Eliminar pedido y factura'),
                          content: const Text(
                            'Este pedido tiene una factura asociada. '
                            '¿Deseas eliminar también la factura?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancelar'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Eliminar ambos'),
                            ),
                          ],
                        ),
                      );
                      
                      if (confirmCascada != true) {
                        return;
                      }
                    }
                    
                    final ok = await vm.remove(p.idPedido, facturasVm: facturasVm);
                    if (!mounted) return;
                    if (ok) {
                      // Recargar ambas listas después de eliminar
                      vm.load();
                      facturasVm.load();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(tieneFactura 
                            ? 'Pedido y factura eliminados correctamente'
                            : 'Pedido eliminado correctamente'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(vm.error ?? 'No se pudo eliminar el pedido'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
