import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../view_models/app_view_model.dart';
import 'fiados_view.dart';
import 'inventory_view.dart';
import 'owner_dashboard_view.dart';
import 'pos_view.dart';
import 'shift_view.dart';

class HomeShell extends StatefulWidget {
  final AppViewModel vm;
  const HomeShell({super.key, required this.vm});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final pages = <Widget>[
      PosView(vm: vm),
      InventoryView(vm: vm),
      FiadosView(vm: vm),
      ShiftView(vm: vm),
      if (vm.isOwner) OwnerDashboardView(vm: vm),
    ];

    final safeIndex = _tabIndex >= pages.length ? 0 : _tabIndex;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              vm.session?.merchant.businessName ?? 'Micro-ERP POS',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            Text(
              '${vm.session?.user.fullName ?? ""} · ${vm.isOwner ? "TITULAR" : "OPERADOR"}',
              key: const ValueKey('role_badge_text'),
              style: const TextStyle(fontSize: 11, color: Color(0xFFC7DCE4)),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const ValueKey('toggle_offline_btn'),
            tooltip: vm.isOffline ? 'Conectar red' : 'Simular Offline',
            icon: Icon(
              vm.isOffline ? Icons.cloud_off : Icons.cloud_done,
              color: vm.isOffline ? Colors.amber : Colors.lightGreenAccent,
            ),
            onPressed: () => vm.toggleOffline(!vm.isOffline),
          ),
          IconButton(
            key: const ValueKey('logout_btn'),
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: vm.logout,
          ),
        ],
      ),
      body: Column(
        children: [
          if (vm.isOffline || vm.outbox.isNotEmpty)
            Container(
              key: const ValueKey('offline_outbox_banner'),
              width: double.infinity,
              color: const Color(0xFFFEF3C7),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.sync_problem,
                      size: 18, color: AppColors.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      vm.isOffline
                          ? 'Sin conexión · Cola offline: ${vm.outbox.length}'
                          : 'Pendientes de sincronizar: ${vm.outbox.length}',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (!vm.isOffline && vm.outbox.isNotEmpty)
                    TextButton(
                      key: const ValueKey('sync_now_btn'),
                      onPressed: vm.syncOutbox,
                      child: const Text('Sincronizar'),
                    ),
                ],
              ),
            ),
          if (vm.errorMessage != null)
            MaterialBanner(
              key: const ValueKey('global_error_banner'),
              backgroundColor: const Color(0xFFFEE2E2),
              content: Text(vm.errorMessage!,
                  style: const TextStyle(color: AppColors.danger)),
              actions: [
                TextButton(
                  onPressed: vm.clearMessages,
                  child: const Text('OK'),
                ),
              ],
            ),
          if (vm.infoMessage != null)
            Container(
              key: const ValueKey('global_info_banner'),
              width: double.infinity,
              color: const Color(0xFFD1FAE5),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      vm.infoMessage!,
                      style: const TextStyle(
                          color: Color(0xFF065F46), fontSize: 12),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: vm.clearMessages,
                  ),
                ],
              ),
            ),
          Expanded(child: pages[safeIndex]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: (idx) {
          vm.clearMessages();
          setState(() => _tabIndex = idx);
        },
        destinations: [
          const NavigationDestination(
            key: ValueKey('nav_pos'),
            icon: Icon(Icons.dialpad),
            label: 'Cobrar',
          ),
          const NavigationDestination(
            key: ValueKey('nav_stock'),
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Stock',
          ),
          const NavigationDestination(
            key: ValueKey('nav_fiados'),
            icon: Icon(Icons.people_outline),
            label: 'Fiados',
          ),
          const NavigationDestination(
            key: ValueKey('nav_caja'),
            icon: Icon(Icons.point_of_sale),
            label: 'Caja',
          ),
          if (vm.isOwner)
            const NavigationDestination(
              key: ValueKey('nav_owner'),
              icon: Icon(Icons.admin_panel_settings),
              label: 'Dueño',
            ),
        ],
      ),
    );
  }
}
