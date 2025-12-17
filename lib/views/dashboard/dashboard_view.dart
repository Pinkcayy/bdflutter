import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/login', (route) => false);
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hola, ${auth.user?.fullName ?? ''}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(auth.user?.email ?? ''),
            const SizedBox(height: 8),
            if (auth.user != null)
              Chip(
                label: Text(auth.user!.role),
                backgroundColor: Colors.indigo.shade50,
              ),
            const SizedBox(height: 24),
            Text(
              'Módulos',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _DashboardCard(
                    icon: Icons.people_alt_outlined,
                    title: 'Clientes',
                    color: Colors.blue,
                    onTap: () =>
                        Navigator.of(context).pushNamed('/clientes'),
                  ),
                  _DashboardCard(
                    icon: Icons.inventory_2_outlined,
                    title: 'Productos',
                    color: Colors.green,
                    onTap: () =>
                        Navigator.of(context).pushNamed('/productos'),
                  ),
                  _DashboardCard(
                    icon: Icons.shopping_cart_outlined,
                    title: 'Pedidos',
                    color: Colors.orange,
                    onTap: () =>
                        Navigator.of(context).pushNamed('/pedidos'),
                  ),
                  _DashboardCard(
                    icon: Icons.receipt_long_outlined,
                    title: 'Facturas',
                    color: Colors.purple,
                    onTap: () =>
                        Navigator.of(context).pushNamed('/facturas'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



