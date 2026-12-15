# P2. Planificación: Costos, Cronograma PERT/CPM y Matriz de Riesgos

## 1. Estimación de Esfuerzo y Presupuesto

### Estimación Ágil + Paramétrica (Story Points y COCOMO II Simplificado)
- **Tamaño funcional estimado:** 20 ítems de trabajo principal sumando **107 Story Points (SP)** (~4.2 KSLOC totales incluyendo boilerplate/generado de `flutter create`, Android/Linux y YAML de Maestro; la lógica propia equivale a ~2.1 KSLOC).
- **Modelo COCOMO II (Post-Arquitectura, `2.94 × 4.2^1.10 × 0.92`):**
  - Arroja `13.1 persona-mes` (~2,000 h) como **cota paramétrica superior**; al contrastarla con la estimación ágil *bottom-up* (107 SP) y reutilización hexagonal, se planificaron y ejecutaron **495 horas reales** en **4.5 semanas con 5 desarrolladores (99 h/persona)**.

### Presupuesto Base de Desarrollo (BAC — Budget at Completion)

| Categoría | Detalle | Horas / Unidad | Tarifa / Costo | Subtotal (S/) |
| :--- | :--- | :---: | :---: | :---: |
| **Talento Ingeniería (5 integrantes)** | Análisis, Backend Go, App Flutter, QA Maestro | 450 h totales (90 h/persona) | S/ 35.00 / h (valorizado) | 15,750.00 |
| **Gestión y Documentación GPS** | PMBOK, EVM, Artículo Typst, Slides | 45 h | S/ 35.00 / h | 1,575.00 |
| **Infraestructura & Herramientas** | GitHub Org, CI/CD, Sandbox Ligo, Emulador AVD | 1 mes | S/ 275.00 | 275.00 |
| **Reserva de Contingencia (Riesgos)** | 4.5% sobre línea base operativa | Global | — | 800.00 |
| **BAC Total Planificado** | | | | **S/ 18,400.00** |

---

## 2. Cronograma Integrado y Ruta Crítica (CPM Determinístico)

La secuencia lógica está modelada mediante **CPM determinístico** sobre las **dependencias nativas `blockedBy` / `blocking` en GitHub** y fecha de corte en GitHub Project #2:

- **Cadena Crítica (Holgura = 0 días):**
  `#2-#5 (BDD)` → `#6 (ADR-01)` → `#7 (CORE-01 Dominio)` → `#11 (BAAS-01 Ligo)` → `#18 (BAAS-02 QR Dinámico)` → `#12 (SEC-01 Webhook HMAC)` → `#13 (SEC-02 WebSocket Hub)` → `#17 (QA-01 E2E Maestro)` → `#21 (DOC-01 Cierre)`
- **Rutas Paralelas (con holgura de 1–3 días):**
  - Rama Core Operativo: `#8 (Arqueo Ciego)`, `#9 (Stock)`, `#10 (Fiados)` en paralelo tras `#7`.
  - Rama Móvil Offline: `#14 (Numpad POS)` y `#15 (Persistencia)` → `#16 (Cola Offline)` → `#19 (RBAC Móvil)`.
  - Rama Tributaria: `#20 (Guardián Nuevo RUS)` tras `#9` y `#12`.

---

## 3. Matriz de Riesgos y Plan de Respuesta

| ID | Riesgo | Prob. (1-5) | Impacto (1-5) | Severidad | Estrategia y Plan de Mitigación | Responsable |
| :---: | :--- | :---: | :---: | :---: | :--- | :--- |
| **R-01** | Incompatibilidad o lentitud de build móvil al usar JS/TS en cliente y servidor | 4 | 4 | **16 (Alta)** | **Mitigar / Cambiar:** Adoptar Go 1.26 (compilación `<1s`) + Flutter 3.50 con pruebas rápidas y SQLite puro (`modernc.org/sqlite`). | Alvaro |
| **R-02** | Fallo de verificación de pagos por suplantación ("yapazo") o webhooks duplicados | 3 | 5 | **15 (Alta)** | **Mitigar:** Verificación criptográfica HMAC-SHA256 en tiempo constante (`hmac.Equal`) + llave de idempotencia única en BD. | Denise |
| **R-03** | Pérdida de ventas en puestos de mercado sin señal móvil estable | 4 | 4 | **16 (Alta)** | **Mitigar:** Cola transaccional *Offline-First* local con UUID idempotente y sincronización `/sync/batch` automática al reconectar. | Fabiana |
| **R-04** | Exposición accidental del saldo acumulado del dueño en vista de empleado | 3 | 5 | **15 (Alta)** | **Evitar:** RBAC asimétrico en dos capas: middleware HTTP `403` en Go + exclusión estructural de pestaña `Dueño` en Flutter. | Denise |
| **R-05** | Retraso en pruebas E2E sobre emulador Android por falta de identificadores UI | 3 | 4 | **12 (Media)** | **Mitigar:** Inyectar `ValueKey` y `SemanticsBinding.ensureSemantics()` desde el día 1; validar con `flutter test` y Maestro. | Mathias |
| **R-06** | Superación inadvertida del límite Nuevo RUS (`S/ 5,000` / `S/ 8,000`) | 3 | 4 | **12 (Media)** | **Mitigar:** Cálculo acumulado en dominio y emisión automática de evento WebSocket + banner al cruzar el **80%**. | Sergio |
