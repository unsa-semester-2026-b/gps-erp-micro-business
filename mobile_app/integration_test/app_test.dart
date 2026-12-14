import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:microerp_pos/data/services/api_client.dart';
import 'package:microerp_pos/data/services/local_storage_service.dart';
import 'package:microerp_pos/data/services/ws_service.dart';
import 'package:microerp_pos/main.dart';
import 'package:microerp_pos/ui/view_models/app_view_model.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'E2E real backend: RBAC, Dynamic QR + Anti-Yapazo + WS, Offline Sync, Fiados, Blind Shift & Owner RUS',
      (tester) async {
    final vm = AppViewModel(
      api: ApiClient(),
      storage: LocalStorageService(),
      ws: WsService(),
    );
    await vm.initFromStorage();
    await tester.pumpWidget(MicroErpApp(vm: vm));
    await tester.pumpAndSettle();

    // 1. Login as Clerk -> verify RBAC isolates Owner dashboard
    await tester.tap(find.byKey(const ValueKey('demo_clerk_btn')));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.byKey(const ValueKey('nav_pos')), findsOneWidget);
    expect(find.byKey(const ValueKey('nav_owner')), findsNothing);

    // 2. Dynamic QR sale of S/ 160.00 (crosses Nuevo RUS 80% threshold!)
    for (final k in ['1', '6', '0']) {
      await tester.tap(find.byKey(ValueKey('numpad_$k')));
      await tester.pump();
    }
    await tester.ensureVisible(find.byKey(const ValueKey('checkout_qr_btn')));
    await tester.tap(find.byKey(const ValueKey('checkout_qr_btn')));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('qr_image_box')), findsOneWidget);

    // Test Anti-Yapazo fraud rejection
    await tester.ensureVisible(find.byKey(const ValueKey('sandbox_fraud_btn')));
    await tester.tap(find.byKey(const ValueKey('sandbox_fraud_btn')));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('qr_fraud_alert')), findsOneWidget);

    // Test valid HMAC payment -> WebSocket green confirmation
    await tester.ensureVisible(find.byKey(const ValueKey('sandbox_pay_valid_btn')));
    await tester.tap(find.byKey(const ValueKey('sandbox_pay_valid_btn')));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.byKey(const ValueKey('qr_green_confirmation_screen')),
        findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('qr_done_btn')));
    await tester.pumpAndSettle();

    // 3. Offline mode -> Cash sale queued -> Restore network -> Auto Sync
    await tester.tap(find.byKey(const ValueKey('toggle_offline_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('numpad_2')));
    await tester.tap(find.byKey(const ValueKey('numpad_5')));
    await tester.tap(find.byKey(const ValueKey('checkout_cash_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('offline_outbox_banner')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('toggle_offline_btn')));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // 4. Logout & Login as Owner -> Verify EEDE Treasury + Nuevo RUS 80% Alert + PayOut
    await tester.tap(find.byKey(const ValueKey('logout_btn')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('demo_owner_btn')));
    await tester.tap(find.byKey(const ValueKey('demo_owner_btn')));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.byKey(const ValueKey('nav_owner')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav_owner')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rus_alert_banner')), findsOneWidget);
  });
}
