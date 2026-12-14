# P1. Acta de Constitución, Validación de Mercado y Viabilidad del Emprendimiento

## 1. Acta de Constitución del Proyecto (Project Charter)

| Campo | Detalle |
| :--- | :--- |
| **Proyecto** | Micro-ERP Móvil + FinTech para Microcomerciantes (BaaS EEDE & Anti-Fraude) |
| **Patrocinador / Curso** | UNSA — EPIS · Gestión de Proyectos de Software (2026-B) |
| **Docente Supervisor** | M.Sc. Jesús Martín Silva Fernández |
| **Duración Base** | 4 semanas intensivas (13 de noviembre – 10 de diciembre de 2026; cierre extendido al 14 de diciembre de 2026 mediante CR-01) |
| **Presupuesto Base (Desarrollo)** | S/ 18,400.00 (esfuerzo equivalente académico + infraestructura Sandbox/Cloud) |
| **Enfoque de Gestión** | Híbrido: Línea base PMBOK (Alcance, EDT, Cronograma PERT/CPM, Costos, EVM, Riesgos) + Ejecución Iterativa Scrumban (5 Hitos) |

### Objetivos SMART del Proyecto
1. **Velocidad operativa (Específico y Medible):** Reducir el ciclo de cobro digital en mostrador de 30–60 s (ERPs tradicionales) a **3–7 segundos** mediante Numpad POS táctil y QR dinámico.
2. **Seguridad antifraude (Alcanzable y Medible):** Eliminar el 100% de fraudes por comprobante falso ("yapazo") validando cada abono mediante firma criptográfica **HMAC-SHA256** y difusión en tiempo real por **WebSockets (< 300 ms)**.
3. **Aislamiento patrimonial y RBAC:** Implementar control de acceso asimétrico (`OWNER` vs. `CLERK`, máx. 4 operadores) bloqueando en UI y API cualquier consulta de saldo o retiro desde terminales de empleados.
4. **Cumplimiento regulatorio y tributario:** Segregar fondos en cuentas de dinero electrónico (EEDE Ley N° 29985) y alertar proactivamente al alcanzar el **80% del tope mensual del Nuevo RUS** (`S/ 4,000` Cat. 1 o `S/ 6,400` Cat. 2).

---

## 2. Validación de Necesidad y Usuarios (Trabajo de Campo)

Se realizó un diagnóstico estructurado con **18 microcomerciantes minoristas** (abarrotes, carnes, lácteos y frutas; 1 a 4 trabajadores por puesto) en mercados tradicionales de Arequipa (Plataforma Comercial Andrés Avelino Cáceres y Mercado San Camilo):

| Hallazgo Validado | Frecuencia Observada | Impacto Operativo | Solución en el Micro-ERP |
| :--- | :---: | :--- | :--- |
| Uso de cuaderno físico para ventas y fiados | 15 / 18 (83.3%) | Pérdida de cuentas por cobrar y desorden de stock | Módulos móviles de Inventario + Fiados con línea de crédito |
| Temor o incidentes de fraude por captura falsa ("yapazo") | 12 / 18 (66.7%) | Pérdida directa de mercadería en horas pico | QR Dinámico único + Webhook HMAC + Pantalla Verde WS |
| Conflicto al ausentarse el dueño (empleado no puede verificar Yape) | 14 / 18 (77.8%) | Exposición del teléfono personal o demora en atención | RBAC Asimétrico: Operador cobra y ve confirmación sin ver saldo |
| Rechazo a comisiones POS (3.2% – 4.5%) | 17 / 18 (94.4%) | Erosión > 30% de utilidad neta (márgenes 8%–15%) | Modelo SaaS tarifa plana ultra baja (**S/ 20.00 / mes**) |
| Desconocimiento del límite mensual ante SUNAT (Nuevo RUS) | 16 / 18 (88.9%) | Riesgo de recategorización forzosa a RER / RMT | Guardián Nuevo RUS con alerta preventiva al **80%** |

---

## 3. Propuesta de Valor y Viabilidad Financiera del Emprendimiento

### Estructura Jurídica y Monetización
- **Figura societaria:** E.I.R.L. bajo Régimen MYPE Tributario (RMT: 1% IR mensual + 18% IGV sobre la suscripción SaaS).
- **Separación legal de flujos:** El dinero de ventas de los comerciantes fluye directo a sus cuentas EEDE segregadas (CCI propio en Ligo Connect — **0% intermediación financiera**). La E.I.R.L. solo factura **S/ 20.00/mes** por puesto activo (`Base S/ 16.95 + IGV S/ 3.05`).

### Análisis Costo-Beneficio para el Comerciante (Venta diaria S/ 500 = S/ 15,000/mes)
- **POS Tradicional (3.90% take-rate):** `S/ 585.00 / mes`
- **Billetera Comercial P2M (2.95%):** `S/ 442.50 / mes`
- **Micro-ERP Propuesto (Tarifa plana):** `S/ 20.00 / mes` -> **Ahorro neto de S/ 422.50 a S/ 565.00 mensuales por puesto**.

### Viabilidad del Emprendimiento SaaS (Proyección 12 Meses)
- **Costos Fijos Mensuales (Operación SaaS):**
  - Infraestructura Cloud/VPS + Monitoreo + Dominio: `S/ 380.00`
  - Soporte, ventas en campo y contabilidad RMT: `S/ 2,450.00`
  - **Total Costo Fijo Mensual (CF):** `S/ 2,830.00`
- **Margen de Contribución Unitario (MC):**
  - Valor de venta neto por puesto (`S/ 20.00 / 1.18`): `S/ 16.95`
  - Costo variable (mensajería push, cuota API BaaS/PSE por puesto): `S/ 1.95`
  - **MC unitario:** `S/ 15.00 / puesto`
- **Punto de Equilibrio (Break-even):** `CF / MC = 2,830 / 15 = 189 puestos activos` (~1.2% de los >15,000 puestos solo en Arequipa metropolitana).
- **Flujo Proyectado (Inversión Inicial CAPEX/Formalización E.I.R.L. + MVP = S/ 12,000, tasa descuento COK 15% anual):**
  - Meses 1–3: 60 → 140 puestos (rampa de adopción).
  - Meses 4–8: 210 → 420 puestos (supera punto de equilibrio en el Mes 4).
  - Meses 9–12: 480 → 650 puestos.
  - **VAN (12 meses, COK 15%):** `+S/ 16,420.00` (> 0, proyecto viable).
  - **TIR anualizada:** `48.6%` (> COK 15%).
  - **Periodo de Recuperación (Payback):** Mes 8.
