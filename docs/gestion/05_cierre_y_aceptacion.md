# P5. Producto, Trazabilidad y Acta de Cierre

## 1. Matriz de Trazabilidad Completa (Requisito ↔ EDT ↔ Issue ↔ Implementación ↔ Verificación)

| Req. | Descripción | EDT | Issue | Módulo / Archivo Principal | Prueba que lo Verifica |
| :--- | :--- | :---: | :---: | :--- | :--- |
| **RF-01** | Onboarding KYC + provisión CCI EEDE Ligo | 1.3.1 | `#2`, `#11` | `application/auth_onboarding_usecase.go`, `auth_view.dart` | `01_onboarding_and_rbac.yaml` |
| **RF-02** | RBAC Asimétrico (Titular vs. Operador máx. 4) | 1.4.4 | `#19` | `httpapi/router.go`, `home_shell.dart` | `TestFullAPIRBAC...`, `widget_test.dart`, `01_onboarding_and_rbac.yaml` |
| **RF-03** | Numpad POS + Carrito rápido (< 7s) | 1.4.1 | `#3`, `#14` | `pos_view.dart`, `app_view_model.dart` | `widget_test.dart`, `02_pos_qr_antifraud_ws.yaml` |
| **RF-04** | QR Dinámico BCRP + Anti-Yapazo HMAC + WS | 1.3.2–1.3.4 | `#18`, `#12`, `#13` | `ligo_client.go`, `pos_webhook_usecase.go`, `ws/hub.go` | `TestWebhookHMAC...`, `02_pos_qr_antifraud_ws.yaml` |
| **RF-05** | Inventario, descuento automático y alertas mínimo | 1.2.4 | `#4`, `#9` | `inventory_fiados_usecase.go`, `inventory_view.dart` | `TestProductStock...`, `03_inventory_and_fiados.yaml` |
| **RF-06** | Cuentas corrientes ("Fiados"), límite y abonos | 1.2.4 | `#5`, `#10` | `domain/customer.go`, `fiados_view.dart` | `TestProductStock...`, `03_inventory_and_fiados.yaml` |
| **RF-07** | Cola Offline-First y Sync Batch Idempotente | 1.4.2–1.4.3 | `#15`, `#16` | `local_storage_service.dart`, `sync_usecase` | `Offline outbox...`, `04_offline_sync_and_shift.yaml` |
| **RF-08** | Turno de caja y Arqueo Ciego (sin saldo visible) | 1.2.4 | `#8` | `domain/shift.go`, `shift_view.dart` | `TestBlindShiftVariance`, `04_offline_sync_and_shift.yaml` |
| **RF-09** | Guardián Nuevo RUS (alerta 80% Cat. 1/2) & PayOut | 1.5.1 | `#20` | `domain/merchant.go`, `owner_dashboard_view.dart` | `TestNuevoRUSThresholdAlerts`, `05_rus_guardian_and_payout.yaml` |
| **RNF-01** | Arquitectura Limpia Hexagonal verificable | 1.2.2 | `#6`, `#7` | `backend/internal/{domain,application,infrastructure}` | `TestHexagonalArchitectureBoundaries` |

---

## 2. Acta de Cierre y Aceptación del Proyecto

| Entregable Final | Estado | Evidencia / Verificación |
| :--- | :---: | :--- |
| **Backend Go 1.26 (Clean Architecture + SQLite + WS + HMAC)** | Aceptado | `go vet ./...` y `go test -v -race ./...` (6/6 suites PASS) |
| **Aplicación Móvil Flutter 3.50 (Android APK + Desktop)** | Aceptado | `flutter analyze` (0 issues) y `flutter test` (3/3 PASS) |
| **Pruebas E2E Móviles (`integration_test` + Maestro 2.14 `Pixel8`)** | Aceptado | 5 flujos YAML ejecutados en emulador Android + capturas |
| **Gobernanza GitHub (5 Milestones + Project #2 + `blockedBy`)** | Aceptado | 20/20 issues cerradas, Roadmap completo y grafo de dependencias |
| **Documentación PMBOK/Ágil, Artículo (`P4`) y Slides (`P8`)** | Aceptado | `docs/gestion/*.md`, `docs/articulo_final.pdf`, `docs/presentacion_final.pdf` |

### Lecciones Aprendidas
1. El uso de lenguajes compilados de verificación rápida (**Go 1.26** en servidor) reduce drásticamente el ciclo de retroalimentación en equipos pequeños frente a stacks interpretados con dependencias pesadas.
2. En pruebas E2E móviles reales sobre Flutter, definir `ValueKey`, `Semantics` y mantener formularios compactos evita fallos por elementos fuera de viewport.
3. Un tablero de tareas sin fechas `Start/End` ni relaciones nativas `blockedBy` impide identificar la ruta crítica; automatizar su sincronización asegura trazabilidad real.
