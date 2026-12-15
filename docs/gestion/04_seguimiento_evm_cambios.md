# P3. Ejecución y Control: Seguimiento EVM, Control de Cambios y Riesgos

## 1. Seguimiento Plan vs. Real mediante Gestión del Valor Ganado (EVM)

**Presupuesto Base (BAC):** `S/ 18,400.00` · **Total Story Points:** `107 SP` (`AC` representa horas reales registradas × tarifa académica valorizada `S/ 35.00/h` + gastos, no desembolso de caja real).

| Corte / Hito | Fecha Corte | PV (Plan) | EV (Ganado) | AC (Real) | SV (`EV-PV`) | CV (`EV-AC`) | SPI (`EV/PV`) | CPI (`EV/AC`) | Interpretación y Acción |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Hito 1: BDD & ADR** | 18 Nov | 4,127 | 4,127 | 3,950 | 0 | +177 | **1.00** | **1.04** | En fecha y bajo costo; BDD completo (#2–#6). |
| **Hito 2: Core Dominio** | 24 Nov | 7,566 | 7,200 | 7,450 | -366 | -250 | **0.95** | **0.97** | Leve retraso en refactor de arquitectura; se aplica **CR-01**. |
| **Hito 3: FinTech & HMAC** | 30 Nov | 12,037 | 11,500 | 11,900 | -537 | -400 | **0.96** | **0.97** | Migración de servidor a Go 1.26 estabiliza velocidad (`<1s` tests). |
| **Hito 4: App Flutter** | 06 Dic | 16,508 | 15,820 | 16,200 | -688 | -380 | **0.96** | **0.98** | Reajuste de 4 días por E2E táctil Maestro (`Pixel8`). |
| **Hito 5: Cierre & QA** | **14 Dic** | **18,400** | **18,400** | **17,950** | **0** | **+450** | **1.00** | **1.03** | **100% del alcance entregado (20/20 issues cerradas).** |

### Resumen Final de Indicadores
- **SPI final = 1.00** (después de replanificación controlada al 14 de diciembre mediante CR-01).
- **CPI final = 1.03** (ahorro neto de `S/ 450.00` respecto al BAC gracias a la velocidad de compilación de Go y compilación cruzada Flutter).
- **Incidencia en tablero inicial detectada y corregida (Acción Correctiva AC-01):** Al 20 Nov el Project #2 solo sincronizaba 15 de 20 tareas, faltaba fecha de inicio en `#16` y carecía de relaciones nativas `blockedBy`. Se automatizó `scripts/sync_github_project.py` para registrar 100% de tareas en Roadmap/Gantt y grafo nativo de dependencias.

---

## 2. Registro de Solicitud de Cambio Controlada (`CR-01`)

| Campo | Detalle |
| :--- | :--- |
| **ID Solicitud** | `CR-01` (24 de noviembre de 2026) |
| **Solicitante** | Alvaro Quispe (`alvaro9rqc`) — Coordinador Técnico |
| **Descripción del Cambio** | Reemplazar el prototipo inicial Node/TS de servidor + React Native por **Backend Go 1.26 (Clean Arch + SQLite puro)** y **Cliente Flutter 3.50**, incorporando pruebas E2E táctiles reales con **Maestro 2.14** sobre emulador Android y ampliando el cierre al **14 de diciembre de 2026**. |
| **Impacto en Alcance** | Positivo (+): Se añade `arch_test.go` automatizado y 5 flujos E2E táctiles reales en Android sin reducir módulos funcionales. |
| **Impacto en Tiempo** | +4 días calendario sobre la fecha tentativa del Hito 5 (10 Dic → 14 Dic 2026). |
| **Impacto en Costo** | Neutro / Favorable (`-S/ 450.00` en horas de depuración gracias a tipado estático Go y tests en `<1s`). |
| **Impacto en Riesgo** | Reduce el riesgo **R-01** de Severidad 16 (Alta) a 4 (Baja) y mitiga **R-05** (E2E móvil determinista). |
| **Decisión del Comité** | **APROBADA** por unanimidad del equipo (5/5) y trazada en el historial de commits y Project #2. |

---

## 3. Seguimiento de Riesgos Materializados y Acciones Correctivas

- **R-05 (Widget fuera de viewport en pantallas compactas):** Detectado en `flutter test` inicial (`checkout_qr_btn` en viewport 600px). **Acción correctiva:** Rediseño compacto de Numpad 4×3 + `ensureVisible` en `widget_test.dart` y `scrollUntilVisible` en flujos Maestro.
- **Desincronización de colaborador `@FabbPP` y tablero incompleto:** Detectado al auditar `gps-erp-micro-business`. **Acción correctiva:** Normalización de identidades, actualización de `README.md`, sincronización de issues `#17`–`#21` y carga de dependencias nativas `blockedBy`/`blocking`.
