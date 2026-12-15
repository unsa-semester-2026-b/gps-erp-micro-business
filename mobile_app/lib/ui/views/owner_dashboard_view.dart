import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../../domain/models.dart';
import '../view_models/app_view_model.dart';

class OwnerDashboardView extends StatelessWidget {
  final AppViewModel vm;
  const OwnerDashboardView({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    final treasury = vm.treasury;
    final rus = vm.rusStatus;

    return SingleChildScrollView(
      key: const ValueKey('owner_dashboard_scroll'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTreasuryCard(context, treasury),
          const SizedBox(height: 12),
          if (rus != null) _buildRusGuardianCard(rus),
          const SizedBox(height: 12),
          _buildOperatorsCard(context),
          const SizedBox(height: 12),
          _buildShiftAuditCard(),
        ],
      ),
    );
  }

  Widget _buildTreasuryCard(
      BuildContext context, TreasurySummaryModel? treasury) {
    return Container(
      key: const ValueKey('owner_treasury_card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.deepTeal,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CUENTA SEGREGADA EEDE LIGO (LEY N° 29985)',
            style: TextStyle(color: Color(0xFFA9C3CE), fontSize: 11),
          ),
          const SizedBox(height: 6),
          Text(
            treasury == null
                ? 'Cargando...'
                : formatSoles(treasury.balanceCents),
            key: const ValueKey('owner_balance_text'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'CCI Propio: ${treasury?.segregatedCci ?? "-"} · ${treasury?.kycStatus ?? ""}',
            key: const ValueKey('owner_cci_text'),
            style: const TextStyle(color: Color(0xFFD5E5EB), fontSize: 12),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            key: const ValueKey('owner_payout_btn'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald),
            icon: const Icon(Icons.account_balance_wallet),
            label: const Text('Retirar Fondos (PayOut 24/7)'),
            onPressed: () => _showPayOutDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _buildRusGuardianCard(RusStatusModel rus) {
    final pct = (rus.usagePercent / 100.0).clamp(0.0, 1.0);
    return Card(
      key: const ValueKey('rus_guardian_card'),
      color: rus.alertTriggered ? const Color(0xFFFEF3C7) : Colors.white,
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
                    'Guardián Tributario Nuevo RUS (Cat. ${rus.category})',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${rus.usagePercent.toStringAsFixed(1)}%',
                  key: const ValueKey('rus_percent_text'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color:
                        rus.alertTriggered ? AppColors.danger : AppColors.emerald,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: pct,
              minHeight: 10,
              backgroundColor: const Color(0xFFE5E7EB),
              color: rus.alertTriggered ? AppColors.amber : AppColors.emerald,
            ),
            const SizedBox(height: 8),
            Text(
              'Acumulado mes: ${formatSoles(rus.monthlySalesCents)} / Tope: ${formatSoles(rus.limitCents)} (Alerta 80%: ${formatSoles(rus.thresholdCents)})',
              style: const TextStyle(fontSize: 12),
            ),
            if (rus.alertTriggered) ...[
              const SizedBox(height: 8),
              Text(
                rus.recommendationText,
                key: const ValueKey('rus_alert_banner'),
                style: const TextStyle(
                  color: Color(0xFF92400E),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOperatorsCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Operadores de Mostrador (${vm.operators.length}/4)',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                TextButton.icon(
                  key: const ValueKey('add_operator_btn'),
                  icon: const Icon(Icons.person_add, size: 18),
                  label: const Text('Agregar'),
                  onPressed: () => _showAddOperatorDialog(context),
                ),
              ],
            ),
            for (final op in vm.operators)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.badge_outlined),
                title: Text(op.fullName),
                subtitle: Text('Usuario: ${op.username} · Solo cobro POS'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildShiftAuditCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Auditoría de Arqueos Ciegos',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 6),
            for (final sh in vm.shiftHistory)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('${sh.operatorName} (${sh.status})'),
                subtitle: sh.status == 'CLOSED'
                    ? Text(
                        'Contado: ${formatSoles(sh.countedCashCents)} · Esperado: ${formatSoles(sh.expectedCashCents)} · Varianza: ${formatSoles(sh.varianceCents)}')
                    : Text('Fondo inicial: ${formatSoles(sh.openingCashCents)}'),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPayOutDialog(BuildContext context) async {
    final destCtrl = TextEditingController(text: 'Yape Titular 959123456');
    final amtCtrl = TextEditingController(text: '50.00');
    final pinCtrl = TextEditingController(text: '4321');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Retiro PayOut EEDE'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('payout_dest_field'),
              controller: destCtrl,
              decoration: const InputDecoration(labelText: 'Destino Yape / CCI'),
            ),
            TextField(
              key: const ValueKey('payout_amount_field'),
              controller: amtCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Monto (S/)'),
            ),
            TextField(
              key: const ValueKey('payout_pin_field'),
              controller: pinCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'PIN de seguridad'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            key: const ValueKey('payout_confirm_btn'),
            onPressed: () async {
              final cents = ((double.tryParse(amtCtrl.text) ?? 0) * 100).round();
              await vm.executePayOut(destCtrl.text, cents, pinCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Autorizar Retiro'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddOperatorDialog(BuildContext context) async {
    final userCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final passCtrl = TextEditingController(text: '1234');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Operador de Mostrador'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('op_username_field'),
              controller: userCtrl,
              decoration: const InputDecoration(labelText: 'Usuario'),
            ),
            TextField(
              key: const ValueKey('op_fullname_field'),
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nombre completo'),
            ),
            TextField(
              key: const ValueKey('op_password_field'),
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Contraseña'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            key: const ValueKey('op_save_btn'),
            onPressed: () async {
              await vm.createOperator(
                  userCtrl.text, nameCtrl.text, passCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Crear Operador'),
          ),
        ],
      ),
    );
  }
}
