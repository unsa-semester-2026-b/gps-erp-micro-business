# P6–P8. Guía de Contribución Individual, Indicadores y Defensa

Este documento resume la contribución verificable de cada integrante para sustentar los criterios individuales **P6 (Contribución personal)**, **P7 (Dominio y aplicación)** y **P8 (Sustentación personal)** de la rúbrica (`12 / 20` puntos).

---

## 1. Alvaro Raul Quispe Condori (`@alvaro9rqc`) — Coordinador Técnico & Backend Core
- **Issues asignadas:** `#2 (BDD-01)`, `#7 (CORE-01)`, `#18 (BAAS-02)`, `#16 (MOB-03)`.
- **Aporte en gestión:** Configuración del tablero GitHub Project #2, automatización de dependencias nativas `blockedBy`, solicitud de cambio `CR-01` y consolidación EVM (`SPI=1.00`, `CPI=1.03`).
- **Aporte técnico:** Entidades puras de dominio (`backend/internal/domain/`), generador QR dinámico interoperable BCRP (`ligo_client.go`), sincronización idempotente (`sync/batch`) y pipeline CI/CD (`.github/workflows/ci.yml`).
- **Indicador clave:** `0` violaciones de frontera hexagonal verificadas por `TestHexagonalArchitectureBoundaries`.

## 2. Fabiana Francinet Pacheco Palo (`@FabbPP`) — Arquitectura Hexagonal, BaaS & Persistencia
- **Issues asignadas:** `#6 (ADR-01)`, `#11 (BAAS-01)`, `#15 (MOB-02)`, `#21 (DOC-01)`.
- **Aporte en gestión:** Definición del ADR-01 (Hexagonal + Offline-First), documentación de cierre (`05_cierre_y_aceptacion.md`) y preparación de diapositivas finales (`presentacion_final.pdf`).
- **Aporte técnico:** Adaptador BaaS EEDE Ligo Connect (provisión de CCI segregado + PayOut 24/7), capa de persistencia SQLite (`modernc.org/sqlite`) y `LocalStorageService` en Flutter.
- **Indicador clave:** Separación 100% de flujos financieros (0% intermediación en cuentas del proveedor).

## 3. Denise Andrea Huacani Jara (`@DeniseHuacani`) — Seguridad HMAC, RBAC & Arqueo Ciego
- **Issues asignadas:** `#3 (BDD-02)`, `#8 (CORE-02)`, `#12 (SEC-01)`, `#19 (MOB-04)`.
- **Aporte en gestión:** Matriz de Trazabilidad (`Requisito ↔ EDT ↔ Prueba`) y mitigación de riesgos críticos `R-02` (yapazo) y `R-04` (exposición patrimonial).
- **Aporte técnico:** Validación criptográfica `HMAC-SHA256` en tiempo constante (`hmac.Equal`), middleware RBAC `OWNER` vs `CLERK`, aislamiento de vistas en `HomeShell` y lógica de Arqueo Ciego (`BlindClose`).
- **Indicador clave:** `100%` de rechazo (`HTTP 401` / `403`) ante webhooks adulterados y accesos no autorizados de operadores.

## 4. Sergio Danilo Hancco Mullisaca (`@shanccom`) — Tiempo Real WebSocket, Stock & Guardián RUS
- **Issues asignadas:** `#4 (BDD-03)`, `#9 (CORE-03)`, `#13 (SEC-02)`, `#20 (TAX-01)`.
- **Aporte en gestión:** Gestión de matriz de riesgos (`R-06` tributario) y análisis del modelo de negocio bajo Nuevo RUS (Cat. 1 `S/ 5,000` / Cat. 2 `S/ 8,000`).
- **Aporte técnico:** Hub WebSocket (`ws/hub.go`) + `WsService` en Flutter para pantalla verde instantánea, descuento automático de inventario con alertas de stock mínimo y algoritmo **Guardián Nuevo RUS** con alerta al `80%`.
- **Indicador clave:** Latencia de notificación push WebSocket `< 100 ms` en red local tras confirmación HMAC.

## 5. Mathias Alonso Barrios Medina (`@mbarrios28`) — Numpad POS, Fiados & QA E2E Maestro
- **Issues asignadas:** `#5 (BDD-04)`, `#10 (CORE-04)`, `#14 (MOB-01)`, `#17 (QA-01)`.
- **Aporte en gestión:** Estudio de validación con 18 microcomerciantes y cálculo de viabilidad financiera (`VAN = +S/ 16,420`, `TIR = 48.6%`, Punto de Equilibrio `189` puestos).
- **Aporte técnico:** Interfaz táctil `PosView` (Numpad + chips de catálogo), módulo `FiadosView` con líneas de crédito y abonos, pruebas `widget_test.dart`, `integration_test/app_test.dart` y 5 flujos E2E en **Maestro 2.14** sobre Android.
- **Indicador clave:** Cobertura E2E >= 90% de flujos críticos de negocio validados con capturas en emulador `Pixel8`.
