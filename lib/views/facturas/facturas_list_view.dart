import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/factura.dart';
import '../../viewmodels/facturas_viewmodel.dart';
import '../../viewmodels/pedidos_viewmodel.dart';

class FacturasListView extends StatefulWidget {
  const FacturasListView({super.key});

  @override
  State<FacturasListView> createState() => _FacturasListViewState();
}

class _FacturasListViewState extends State<FacturasListView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<FacturasViewModel>().load());
  }

  Future<void> _openForm() async {
    final result = await Navigator.of(context).pushNamed('/facturas/add');
    if (result == true && mounted) {
      context.read<FacturasViewModel>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FacturasViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Facturas'),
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
        child: vm.facturas.isEmpty
            ? ListView(
          children: const [
            SizedBox(height: 80),
            Center(child: Text('No hay facturas registradas')),
          ],
        )
            : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: vm.facturas.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final Factura f = vm.facturas[index];
            final fecha = f.fecha.toLocal().toIso8601String().substring(0, 10);

            return ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text('Factura #${f.nro ?? f.idFactura}'),
              subtitle: Text('Pedido: ${f.idPedido} - $fecha'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Eliminar factura'),
                      content: const Text('¿Seguro que deseas eliminar esta factura?'),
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
                    final ok = await vm.remove(f.idFactura);
                    if (!mounted) return;
                    if (ok) {
                      // Recargar lista de facturas y pedidos
                      vm.load();
                      context.read<PedidosViewModel>().load();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Factura eliminada correctamente'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(vm.error ?? 'No se pudo eliminar la factura'),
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
