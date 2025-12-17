import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/cliente.dart';
import '../../viewmodels/clientes_viewmodel.dart';

class ClientesListView extends StatefulWidget {
  const ClientesListView({super.key});

  @override
  State<ClientesListView> createState() => _ClientesListViewState();
}

class _ClientesListViewState extends State<ClientesListView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
          () => context.read<ClientesViewModel>().load(),
    );
  }

  Future<void> _openForm({Cliente? cliente}) async {
    final result = await Navigator.of(context).pushNamed(
      '/clientes/add',
      arguments: cliente,
    );

    if (result == true && mounted) {
      context.read<ClientesViewModel>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClientesViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes'),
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
          child: Text(
            vm.error!,
            textAlign: TextAlign.center,
          ),
        ),
      )
          : RefreshIndicator(
        onRefresh: vm.load,
        child: vm.clientes.isEmpty
            ? ListView(
          children: const [
            SizedBox(height: 80),
            Center(child: Text('No hay clientes registrados')),
          ],
        )
            : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: vm.clientes.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final c = vm.clientes[index];
            return ListTile(
              leading: CircleAvatar(
                child: Text('${index + 1}'),
              ),
              title: Text(c.nombre),
              subtitle: Text(c.email),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () =>
                        _openForm(cliente: c),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final confirm =
                      await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text(
                              'Eliminar cliente'),
                          content: const Text(
                              '¿Seguro que deseas eliminar este cliente?'),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(
                                      context, false),
                              child:
                              const Text('Cancelar'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(
                                      context, true),
                              child:
                              const Text('Eliminar'),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        final ok =
                        await vm.remove(c.idCliente);
                        if (!mounted) return;
                        if (!ok) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'No se pudo eliminar el cliente'),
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
