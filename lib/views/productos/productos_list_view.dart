import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/producto.dart';
import '../../viewmodels/productos_viewmodel.dart';

class ProductosListView extends StatefulWidget {
  const ProductosListView({super.key});

  @override
  State<ProductosListView> createState() => _ProductosListViewState();
}

class _ProductosListViewState extends State<ProductosListView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ProductosViewModel>().load());
  }

  Future<void> _openForm({Producto? producto}) async {
    final result = await Navigator.of(context).pushNamed(
      '/productos/add',
      arguments: producto,
    );

    if (result == true && mounted) {
      context.read<ProductosViewModel>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductosViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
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
        child: vm.productos.isEmpty
            ? ListView(
          children: const [
            SizedBox(height: 80),
            Center(child: Text('No hay productos registrados')),
          ],
        )
            : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: vm.productos.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final p = vm.productos[index];
            return ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text(p.nombre),
              subtitle: Text('Bs. ${p.precio.toStringAsFixed(2)}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _openForm(producto: p),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Eliminar producto'),
                          content: const Text(
                            '¿Seguro que deseas eliminar este producto?',
                          ),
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
                        final ok = await vm.remove(p.idProd);
                        if (!mounted) return;
                        if (!ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('No se pudo eliminar el producto'),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
