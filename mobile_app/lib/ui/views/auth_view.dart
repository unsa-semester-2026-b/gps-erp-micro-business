import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../view_models/app_view_model.dart';

class AuthView extends StatefulWidget {
  final AppViewModel vm;
  const AuthView({super.key, required this.vm});

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _showKyc = false;

  // KYC registration fields
  final _bizCtrl = TextEditingController(text: 'Bodega La Esperanza');
  final _ownerCtrl = TextEditingController(text: 'María Quispe');
  final _dniCtrl = TextEditingController(text: '45678912');
  final _phoneCtrl = TextEditingController(text: '959888777');
  final _regUserCtrl = TextEditingController(text: 'maria_titular');
  final _regPassCtrl = TextEditingController(text: '1234');
  final _pinCtrl = TextEditingController(text: '9988');
  int _rusCat = 1;
  bool _kycSelfieAck = true;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _bizCtrl.dispose();
    _ownerCtrl.dispose();
    _dniCtrl.dispose();
    _phoneCtrl.dispose();
    _regUserCtrl.dispose();
    _regPassCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.deepTeal,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Micro-ERP FinTech POS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Cobros QR Dinámicos Anti-Yapazo · EEDE Ligo · Nuevo RUS',
                      style: TextStyle(color: Color(0xFFD5E5EB), fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (vm.infoMessage != null)
                Container(
                  key: const ValueKey('auth_info_banner'),
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1FAE5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    vm.infoMessage!,
                    style: const TextStyle(color: Color(0xFF065F46)),
                  ),
                ),
              if (vm.errorMessage != null)
                Container(
                  key: const ValueKey('auth_error_banner'),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    vm.errorMessage!,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      key: const ValueKey('mode_login_tab'),
                      label: const Text('Iniciar Sesión'),
                      selected: !_showKyc,
                      onSelected: (_) => setState(() => _showKyc = false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      key: const ValueKey('mode_kyc_tab'),
                      label: const Text('Onboarding KYC'),
                      selected: _showKyc,
                      onSelected: (_) => setState(() => _showKyc = true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (!_showKyc) _buildLoginForm(vm) else _buildKycForm(vm),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm(AppViewModel vm) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Acceso al Puesto',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('login_username_field'),
              controller: _userCtrl,
              decoration: const InputDecoration(
                labelText: 'Usuario',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('login_password_field'),
              controller: _passCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Contraseña',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              key: const ValueKey('login_submit_btn'),
              onPressed: vm.isLoading
                  ? null
                  : () => vm.login(_userCtrl.text, _passCtrl.text),
              child: vm.isLoading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Ingresar'),
            ),
            const Divider(height: 28),
            const Text(
              'Accesos Rápidos Demo (RBAC Asimétrico)',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const ValueKey('demo_clerk_btn'),
              icon: const Icon(Icons.point_of_sale),
              label: const Text('Entrar como Operador (cajero1)'),
              onPressed: vm.isLoading ? null : () => vm.login('cajero1', '1234'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('demo_owner_btn'),
              icon: const Icon(Icons.verified_user),
              label: const Text('Entrar como Titular (titular)'),
              onPressed: vm.isLoading ? null : () => vm.login('titular', '1234'),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              key: const ValueKey('reset_demo_btn'),
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reiniciar Datos Demo (Idempotente)'),
              onPressed: vm.isLoading ? null : vm.resetDemoData,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKycForm(AppViewModel vm) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Registro Titular & Cuenta EEDE Ligo (SBS)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('kyc_business_field'),
              controller: _bizCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre del Puesto / Bodega',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('kyc_owner_field'),
              controller: _ownerCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre del Titular',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('kyc_dni_field'),
                    controller: _dniCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'DNI (8 dígitos)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: const ValueKey('kyc_phone_field'),
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Celular',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              key: const ValueKey('kyc_rus_dropdown'),
              initialValue: _rusCat,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Categoría Nuevo RUS',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 1,
                  child: Text(
                    'Cat. 1 (hasta S/ 5,000/mes)',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                DropdownMenuItem(
                  value: 2,
                  child: Text(
                    'Cat. 2 (hasta S/ 8,000/mes)',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              onChanged: (v) => setState(() => _rusCat = v ?? 1),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('kyc_username_field'),
                    controller: _regUserCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Usuario Titular',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: const ValueKey('kyc_password_field'),
                    controller: _regPassCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Clave',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('kyc_pin_field'),
              controller: _pinCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'PIN de Retiros EEDE (4 dígitos)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const ValueKey('kyc_selfie_checkbox'),
              contentPadding: EdgeInsets.zero,
              value: _kycSelfieAck,
              onChanged: (v) => setState(() => _kycSelfieAck = v ?? false),
              title: const Text(
                'Validación biométrica DNI + Selfie completada',
                style: TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              key: const ValueKey('kyc_submit_btn'),
              onPressed: vm.isLoading
                  ? null
                  : () => vm.registerKyc({
                        'business_name': _bizCtrl.text,
                        'owner_name': _ownerCtrl.text,
                        'owner_dni': _dniCtrl.text,
                        'phone': _phoneCtrl.text,
                        'email': 'titular@negocio.pe',
                        'rus_category': _rusCat,
                        'username': _regUserCtrl.text,
                        'password': _regPassCtrl.text,
                        'withdrawal_pin': _pinCtrl.text,
                        'kyc_selfie_ack': _kycSelfieAck,
                      }),
              child: const Text('Crear Cuenta EEDE & Comenzar'),
            ),
          ],
        ),
      ),
    );
  }
}
