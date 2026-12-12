import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';

import 'core/app_theme.dart';
import 'data/services/api_client.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/ws_service.dart';
import 'ui/view_models/app_view_model.dart';
import 'ui/views/auth_view.dart';
import 'ui/views/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SemanticsBinding.instance.ensureSemantics();

  final vm = AppViewModel(
    api: ApiClient(),
    storage: LocalStorageService(),
    ws: WsService(),
  )..initFromStorage();

  runApp(MicroErpApp(vm: vm));
}

class MicroErpApp extends StatelessWidget {
  final AppViewModel vm;
  const MicroErpApp({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Micro-ERP FinTech POS',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: ListenableBuilder(
        listenable: vm,
        builder: (_, _) =>
            vm.isAuthenticated ? HomeShell(vm: vm) : AuthView(vm: vm),
      ),
    );
  }
}
