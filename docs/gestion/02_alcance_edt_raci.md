# P2. Planificación: Alcance, EDT/WBS y Matriz RACI

## 1. Enunciado del Alcance (Scope Statement)

### Descripción del Producto
Sistema Micro-ERP móvil *Offline-First* compuesto por una aplicación móvil **Flutter 3.50** y un servidor **Go 1.26** bajo **Arquitectura Limpia / Hexagonal**, integrado con simulación BaaS **EEDE Ligo Connect** para cobranza interoperable por QR dinámico con validación criptográfica **HMAC-SHA256**, notificación instantánea **WebSocket**, control **RBAC asimétrico**, gestión de **Inventario**, **Fiados**, **Arqueo Ciego** y **Guardián Nuevo RUS**.

### Inclusiones (Dentro del Alcance)
1. Onboarding KYC del titular y provisión de CCI segregado EEDE (entorno Sandbox Ligo).
2. Gestión de hasta 4 operadores por tienda bajo RBAC asimétrico (`OWNER` vs. `CLERK`).
3. Numpad POS táctil + selección rápida de productos + cobro QR Dinámico, Efectivo y Fiado.
4. Receptor de Webhooks con firma HMAC-SHA256, bloqueo anti-yapazo e idempotencia.
5. Hub WebSocket en tiempo real para confirmación verde en pantalla del cajero.
6. Cola transaccional *Offline-First* con sincronización por lotes idempotente (`/sync/batch`).
7. Inventario con descuento automático de stock y alertas de stock mínimo.
8. Cuentas corrientes ("fiados") con tope de crédito y registro de abonos.
9. Apertura y cierre de turno con **arqueo ciego** y auditoría de varianza para el titular.
10. Guardián tributario Nuevo RUS (Cat. 1 y Cat. 2) con alertas al **80%**.
11. Suite de pruebas unitarias, de arquitectura (`arch_test.go`), `integration_test` y E2E móvil con **Maestro** en emulador Android.

### Exclusiones (Fuera del Alcance v1.0)
- Emisión real en producción ante SUNAT OSE/PSE (se modela la estructura tributaria y alertas Nuevo RUS).
- Conexión con credenciales productivas bancarias reales de Ligo (se implementa adaptador BaaS completo en modo Sandbox criptográfico real con HMAC-SHA256).
- Despliegue en tiendas públicas Google Play / App Store y hardware POS físico con impresora térmica.

---

## 2. Estructura de Desglose del Trabajo (EDT / WBS — 4 Niveles)

```text
1.0 Micro-ERP Móvil + FinTech (BaaS EEDE)
├── 1.1 Gestión, Viabilidad y Línea Base (PMBOK + Scrumban)
│   ├── 1.1.1 Acta de Constitución y Validación de Campo (P1)
│   ├── 1.1.2 Enunciado de Alcance, EDT y Matriz RACI (P2)
│   ├── 1.1.3 Estimación de Costos, PERT/CPM y Riesgos (P2)
│   └── 1.1.4 Seguimiento EVM, Control de Cambios y Cierre (P3, P5)
├── 1.2 Arquitectura, Dominio y Especificaciones BDD (Hitos 1–2)
│   ├── 1.2.1 Especificaciones BDD (Onboarding, POS, Stock, Fiados) [#2-#5]
│   ├── 1.2.2 ADR-01 Arquitectura Limpia Hexagonal & Offline-First [#6]
│   ├── 1.2.3 Modelado Entidades Puras de Dominio (Go domain/) [#7]
│   └── 1.2.4 Casos de Uso Core (Arqueo Ciego, Venta/Stock, Fiados) [#8-#10]
├── 1.3 Integración FinTech BaaS & Seguridad Tiempo Real (Hito 3)
│   ├── 1.3.1 Cliente Sandbox EEDE Ligo (KYC & CCI Segregado) [#11]
│   ├── 1.3.2 Generador QR Dinámico Interoperable BCRP [#18]
│   ├── 1.3.3 Receptor Webhooks HMAC-SHA256 Anti-Yapazo [#12]
│   └── 1.3.4 Hub WebSocket Tiempo Real para Pantalla Cajero [#13]
├── 1.4 Aplicación Móvil Flutter & Offline-First (Hito 4)
│   ├── 1.4.1 Interfaz Numpad POS Táctil + Catálogo Rápido [#14]
│   ├── 1.4.2 Persistencia Local & Caché Productos/Clientes [#15]
│   ├── 1.4.3 Cola Offline-First & Sync Batch Idempotente [#16]
│   └── 1.4.4 RBAC Móvil Asimétrico (Operador vs. Dashboard Titular) [#19]
└── 1.5 Cumplimiento Tributario, QA E2E & Sustentación (Hito 5)
    ├── 1.5.1 Guardián Topes Nuevo RUS (Alertas 80%) [#20]
    ├── 1.5.2 Pruebas Go/Flutter + integration_test + Maestro Android [#17]
    └── 1.5.3 Artículo Propuesta Final (Typst) y Sustentación [#21]
```

---

## 3. Matriz de Responsabilidades (RACI)

**Leyenda:** `R` = Responsable (ejecuta), `A` = Aprobador (rinde cuentas), `C` = Consultado, `I` = Informado.

| Paquete EDT / Issue | Alvaro (`alvaro9rqc`) | Denise (`DeniseHuacani`) | Sergio (`shanccom`) | Mathias (`mbarrios28`) | Fabiana (`FabbPP`) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **1.1 Gestión PMBOK, EVM & Tablero Project #2** | **A / R** | C | C | C | C |
| **1.2.1–1.2.2 BDD & ADR Arquitectura Hexagonal (`#2`–`#6`)** | **A** | R (`#3`) | R (`#4`) | R (`#5`) | **R (`#6`)** |
| **1.2.3–1.2.4 Dominio Puro & Casos de Uso Core (`#7`–`#10`)** | **R (`#7`)** | **R (`#8`)** | **R (`#9`)** | **R (`#10`)** | C |
| **1.3.1–1.3.2 BaaS Ligo KYC & QR Dinámico (`#11`, `#18`)** | **R (`#18`)** | C | C | I | **R (`#11`)** |
| **1.3.3–1.3.4 Webhooks HMAC & WebSocket Hub (`#12`, `#13`)** | C | **R (`#12`)** | **R (`#13`)** | I | C |
| **1.4.1–1.4.4 App Flutter POS, Offline & RBAC (`#14`–`#16`, `#19`)** | **R (`#16`)** | **R (`#19`)** | C | **R (`#14`)** | **R (`#15`)** |
| **1.5.1 Guardián Nuevo RUS (`#20`)** | C | I | **R (`#20`)** | C | I |
| **1.5.2 QA, `arch_test`, `integration_test` & Maestro (`#17`)** | C | C | C | **R (`#17`)** | C |
| **1.5.3 Artículo, Slides & Sustentación (`#21`)** | C | C | C | C | **A / R (`#21`)** |
