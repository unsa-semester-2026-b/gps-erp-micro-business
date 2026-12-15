import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../../domain/models.dart';
import '../view_models/app_view_model.dart';

class FiadosView extends StatelessWidget {
  final AppViewModel vm;
  const FiadosView({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Cuentas Corrientes (${vm.customers.length})',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
              ElevatedButton.icon(
                key: const ValueKey('add_customer_btn'),
                icon: const Icon(Icons.person_add_alt_1, size: 18),
                label: const Text('Cliente'),
                onPressed: () => _showAddCustomerDialog(context),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            key: const ValueKey('fiados_list'),
            padding: const EdgeInsets.all(14),
            itemCount: vm.customers.length,
            itemBuilder: (_, i) {
              final c = vm.customers[i];
              final ratio = c.creditLimitCents > 0
                  ? (c.debtCents / c.creditLimitCents).clamp(0.0, 1.0)
                  : 0.0;
              return Card(
                key: ValueKey('customer_card_${c.name}'),
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              c.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          ),
                          if (c.debtCents > 0)
                            ElevatedButton(
                              key: ValueKey('abonar_${c.name}_btn'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.emerald,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                              ),
                              onPressed: () => _showAbonoDialog(context, c),
                              child: const Text('Abonar'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Deuda: ${formatSoles(c.debtCents)} · Límite: ${formatSoles(c.creditLimitCents)}',
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: ratio,
                        backgroundColor: const Color(0xFFE5E7EB),
                        color: ratio > 0.8 ? AppColors.danger : AppColors.amber,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _showAddCustomerDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: '959000111');
    final limitCtrl = TextEditingController(text: '100.00');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Cliente de Fiados'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('cust_name_field'),
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nombre completo'),
            ),
            TextField(
              key: const ValueKey('cust_phone_field'),
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: 'Teléfono'),
            ),
            TextField(
              key: const ValueKey('cust_limit_field'),
              controller: limitCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Línea de crédito (S/)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            key: const ValueKey('cust_save_btn'),
            onPressed: () async {
              final limit =
                  ((double.tryParse(limitCtrl.text) ?? 0) * 100).round();
              await vm.createCustomer({
                'name': nameCtrl.text,
                'phone': phoneCtrl.text,
                'credit_limit_cents': limit,
              });
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAbonoDialog(BuildContext context, CustomerItem c) async {
    final ctrl = TextEditingController(
      text: (c.debtCents / 100.0).toStringAsFixed(2),
    );
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Registrar Abono — ${c.name}'),
        content: TextField(
          key: const ValueKey('abono_amount_field'),
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Monto a abonar (S/)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            key: const ValueKey('abono_confirm_btn'),
            onPressed: () async {
              final cents = ((double.tryParse(ctrl.text) ?? 0) * 100).round();
              await vm.recordFiadoPayment(c.id, cents);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Confirmar Abono'),
          ),
        ],
      ),
    );
  }
}
