import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../../domain/models.dart';
import '../view_models/app_view_model.dart';

class ShiftView extends StatelessWidget {
  final AppViewModel vm;
  const ShiftView({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    final shift = vm.currentShift;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: shift == null
                  ? _buildNoShift(context)
                  : _buildOpenShift(context, shift),
            ),
          ),
          if (vm.lastClosedShift != null) ...[
            const SizedBox(height: 12),
            Card(
              key: const ValueKey('blind_close_receipt_card'),
              color: const Color(0xFFECFDF5),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Arqueo Ciego Registrado',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: AppColors.emerald),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Efectivo declarado: ${formatSoles(vm.lastClosedShift!.countedCashCents)}',
                    ),
                    Text(
                      vm.isOwner
                          ? 'Esperado: ${formatSoles(vm.lastClosedShift!.expectedCashCents)} · Varianza: ${formatSoles(vm.lastClosedShift!.varianceCents)}'
                          : 'Auditoría enviada al Titular (monto esperado oculto por RBAC).',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            'Ventas del Turno Actual (${vm.currentShiftSales.length})',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (final s in vm.currentShiftSales)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  s.method == 'QR_DYNAMIC'
                      ? Icons.qr_code_2
                      : s.method == 'FIADO'
                          ? Icons.receipt_long
                          : Icons.payments,
                  color: AppColors.deepTeal,
                ),
                title: Text(formatSoles(s.totalCents),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                    '${s.method} · ${s.status}${s.offlineQueued ? ' (Sincronizado Offline)' : ''}'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNoShift(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Caja Cerrada',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Abre un turno ingresando el fondo inicial en efectivo para registrar ventas.',
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          key: const ValueKey('open_shift_btn'),
          icon: const Icon(Icons.lock_open),
          label: const Text('Abrir Turno de Caja'),
          onPressed: () => _showOpenDialog(context),
        ),
      ],
    );
  }

  Widget _buildOpenShift(BuildContext context, ShiftRecord shift) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Turno Activo',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Chip(
              backgroundColor: const Color(0xFFD1FAE5),
              label: const Text('ABIERTO',
                  style: TextStyle(
                      color: AppColors.emerald, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text('Responsable: ${shift.operatorName}'),
        Text('Fondo inicial: ${formatSoles(shift.openingCashCents)}'),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          key: const ValueKey('blind_close_shift_btn'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.amber),
          icon: const Icon(Icons.fact_check),
          label: const Text('Cerrar Turno (Arqueo Ciego)'),
          onPressed: () => _showCloseDialog(context),
        ),
      ],
    );
  }

  Future<void> _showOpenDialog(BuildContext context) async {
    final ctrl = TextEditingController(text: '100.00');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Abrir Turno de Caja'),
        content: TextField(
          key: const ValueKey('open_shift_cash_field'),
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Fondo inicial (S/)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            key: const ValueKey('open_shift_confirm_btn'),
            onPressed: () async {
              final cents = ((double.tryParse(ctrl.text) ?? 0) * 100).round();
              await vm.openShift(cents);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Abrir Turno'),
          ),
        ],
      ),
    );
  }

  Future<void> _showCloseDialog(BuildContext context) async {
    final ctrl = TextEditingController(text: '100.00');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Arqueo Ciego de Caja'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Ingresa el efectivo físico contado en caja. Por seguridad, el sistema no muestra el saldo esperado.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('blind_close_amount_field'),
              controller: ctrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Efectivo contado (S/)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            key: const ValueKey('blind_close_confirm_btn'),
            onPressed: () async {
              final cents = ((double.tryParse(ctrl.text) ?? 0) * 100).round();
              await vm.blindCloseShift(cents);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Confirmar Cierre'),
          ),
        ],
      ),
    );
  }
}
