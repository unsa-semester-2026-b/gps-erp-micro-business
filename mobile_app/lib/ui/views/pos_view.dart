import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/app_theme.dart';
import '../../domain/models.dart';
import '../view_models/app_view_model.dart';

class PosView extends StatelessWidget {
  final AppViewModel vm;
  const PosView({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    // Show dynamic QR or instant Green Confirmation overlay when active.
    if (vm.confirmedQrSale != null) {
      return _GreenConfirmationView(
        sale: vm.confirmedQrSale!,
        onDone: vm.dismissQrModal,
      );
    }
    if (vm.pendingQrSale != null) {
      return _DynamicQrView(vm: vm, sale: vm.pendingQrSale!);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildAmountCard(),
          const SizedBox(height: 10),
          _buildQuickProducts(),
          const SizedBox(height: 10),
          _buildNumpad(),
          const SizedBox(height: 12),
          _buildCheckoutActions(context),
        ],
      ),
    );
  }

  Widget _buildAmountCard() {
    final amountText = formatSoles(vm.activeAmountCents);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.deepTeal,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'MONTO A COBRAR',
                style: TextStyle(color: Color(0xFFA9C3CE), fontSize: 12),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (vm.cart.isNotEmpty)
                    TextButton(
                      key: const ValueKey('pos_clear_cart_btn'),
                      onPressed: vm.clearCartAndAmount,
                      child: const Text('Limpiar',
                          style: TextStyle(color: Colors.amber)),
                    ),
                  TextButton(
                    key: const ValueKey('numpad_C'),
                    onPressed: () => vm.tapNumpad('C'),
                    child: const Text('C',
                        style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
          Semantics(
            label: 'Monto a cobrar $amountText',
            child: Text(
              amountText,
              key: const ValueKey('pos_amount_display'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (vm.cart.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: vm.cart
                  .map((c) => Chip(
                        backgroundColor: const Color(0xFF284F5E),
                        label: Text(
                          '${c.quantity}x ${c.product.name}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 11),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickProducts() {
    if (vm.products.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 52,
      child: ListView.separated(
        key: const ValueKey('pos_quick_products_list'),
        scrollDirection: Axis.horizontal,
        itemCount: vm.products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final p = vm.products[i];
          return ActionChip(
            key: ValueKey('quick_product_${p.sku}'),
            backgroundColor: AppColors.cardBg,
            label: Text('${p.name} (${formatSoles(p.priceCents)})'),
            onPressed: () => vm.addProductToCart(p),
          );
        },
      ),
    );
  }

  Widget _buildNumpad() {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['.', '0', 'DEL'],
    ];
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                for (var i = 0; i < row.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        key: ValueKey(
                            row[i] == '.' ? 'numpad_dot' : 'numpad_${row[i]}'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => vm.tapNumpad(row[i]),
                        child: Text(
                          row[i] == 'DEL' ? '⌫' : row[i],
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deepTeal,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCheckoutActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          key: const ValueKey('checkout_qr_btn'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.emerald,
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
          icon: const Icon(Icons.qr_code_2),
          label: const Text(
            'Cobrar con QR Dinámico',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          onPressed: vm.isLoading ? null : () => vm.startDynamicQrSale(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                key: const ValueKey('checkout_cash_btn'),
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Efectivo'),
                onPressed: vm.isLoading
                    ? null
                    : () => vm.checkoutCashOrFiado(method: 'CASH'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                key: const ValueKey('checkout_fiado_btn'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.amber,
                ),
                icon: const Icon(Icons.receipt_long),
                label: const Text('Fiado'),
                onPressed: vm.isLoading
                    ? null
                    : () => _pickFiadoCustomer(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickFiadoCustomer(BuildContext context) async {
    if (vm.activeAmountCents <= 0) {
      vm.checkoutCashOrFiado(method: 'FIADO');
      return;
    }
    if (vm.customers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay clientes registrados para fiado.')),
      );
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Seleccionar Cliente (Línea de Crédito)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            for (final c in vm.customers)
              ListTile(
                key: ValueKey('fiado_pick_${c.name}'),
                title: Text(c.name),
                subtitle: Text(
                  'Disponible: ${formatSoles(c.availableCents)} / Tope: ${formatSoles(c.creditLimitCents)}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(ctx);
                  vm.checkoutCashOrFiado(method: 'FIADO', customerId: c.id);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _DynamicQrView extends StatelessWidget {
  final AppViewModel vm;
  final SaleRecord sale;
  const _DynamicQrView({required this.vm, required this.sale});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Escanea con Yape / Plin',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                formatSoles(sale.totalCents),
                key: const ValueKey('qr_amount_text'),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.deepTeal,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                key: const ValueKey('qr_image_box'),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE7DEC8)),
                ),
                child: QrImageView(
                  data: sale.qrPayload,
                  size: 190,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'TX: ${sale.qrTransactionId}',
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              const SizedBox(height: 10),
              if (vm.qrFraudError != null)
                Container(
                  key: const ValueKey('qr_fraud_alert'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.danger),
                  ),
                  child: Text(
                    vm.qrFraudError!,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              const Divider(height: 22),
              const Text(
                'Simulador Sandbox Ligo Connect (Dev/QA)',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  key: const ValueKey('sandbox_pay_valid_btn'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emerald),
                  icon: const Icon(Icons.verified),
                  label: const Text('Simular Pago Yape (HMAC Válido)'),
                  onPressed: vm.simulateValidQrPayment,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const ValueKey('sandbox_fraud_btn'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                  ),
                  icon: const Icon(Icons.gpp_bad),
                  label: const Text('Simular Yapazo (Firma Falsa)'),
                  onPressed: vm.simulateFraudQrAttempt,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                key: const ValueKey('qr_cancel_btn'),
                onPressed: vm.dismissQrModal,
                child: const Text('Cancelar cobro'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GreenConfirmationView extends StatelessWidget {
  final SaleRecord sale;
  final VoidCallback onDone;
  const _GreenConfirmationView({required this.sale, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('qr_green_confirmation_screen'),
      width: double.infinity,
      color: AppColors.emeraldBright,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, color: Colors.white, size: 88),
          const SizedBox(height: 16),
          const Text(
            '¡PAGO CONFIRMADO!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            formatSoles(sale.totalCents),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Verificado criptográficamente por Webhook HMAC\nEntregue la mercadería con seguridad.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 14),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            key: const ValueKey('qr_done_btn'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.emerald,
            ),
            onPressed: onDone,
            child: const Text('Nueva Venta',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
