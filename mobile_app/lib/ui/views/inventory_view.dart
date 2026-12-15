import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../../domain/models.dart';
import '../view_models/app_view_model.dart';

class InventoryView extends StatelessWidget {
  final AppViewModel vm;
  const InventoryView({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    final low = vm.lowStockProducts;
    return Column(
      children: [
        if (low.isNotEmpty)
          Container(
            key: const ValueKey('low_stock_banner'),
            width: double.infinity,
            color: const Color(0xFFFEF3C7),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(
              'Alerta Stock Mínimo: ${low.map((e) => '${e.name} (${e.stock})').join(', ')}',
              style: const TextStyle(
                color: Color(0xFF92400E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Productos (${vm.products.length})',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
              ElevatedButton.icon(
                key: const ValueKey('add_product_btn'),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Nuevo'),
                onPressed: () => _showCreateDialog(context),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            key: const ValueKey('inventory_list'),
            padding: const EdgeInsets.all(14),
            itemCount: vm.products.length,
            itemBuilder: (_, i) {
              final p = vm.products[i];
              return Card(
                key: ValueKey('product_card_${p.sku}'),
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(p.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    '${p.sku} · ${formatSoles(p.priceCents)} · Mín: ${p.minStock}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Chip(
                        backgroundColor: p.isLowStock
                            ? const Color(0xFFFEE2E2)
                            : const Color(0xFFD1FAE5),
                        label: Text(
                          'Stock: ${p.stock}',
                          style: TextStyle(
                            color: p.isLowStock
                                ? AppColors.danger
                                : AppColors.emerald,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        key: ValueKey('restock_${p.sku}_btn'),
                        tooltip: 'Reponer +5',
                        icon: const Icon(Icons.add_box_outlined),
                        onPressed: () => vm.restockProduct(p, 5),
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

  Future<void> _showCreateDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final skuCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '5.00');
    final stockCtrl = TextEditingController(text: '10');
    final minCtrl = TextEditingController(text: '3');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Producto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const ValueKey('prod_sku_field'),
                controller: skuCtrl,
                decoration: const InputDecoration(labelText: 'SKU'),
              ),
              TextField(
                key: const ValueKey('prod_name_field'),
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              TextField(
                key: const ValueKey('prod_price_field'),
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Precio (S/)'),
              ),
              TextField(
                key: const ValueKey('prod_stock_field'),
                controller: stockCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stock inicial'),
              ),
              TextField(
                key: const ValueKey('prod_min_field'),
                controller: minCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stock mínimo'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            key: const ValueKey('prod_save_btn'),
            onPressed: () async {
              final price =
                  ((double.tryParse(priceCtrl.text) ?? 0) * 100).round();
              await vm.createProduct({
                'sku': skuCtrl.text.isEmpty ? 'SKU-NEW' : skuCtrl.text,
                'name': nameCtrl.text,
                'category': 'General',
                'price_cents': price,
                'cost_cents': (price * 0.8).round(),
                'stock': int.tryParse(stockCtrl.text) ?? 0,
                'min_stock': int.tryParse(minCtrl.text) ?? 2,
              });
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
