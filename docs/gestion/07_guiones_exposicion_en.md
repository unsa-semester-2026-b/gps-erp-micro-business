# Presentation Scripts & Live Demo Guide (Max 2 Minutes per Member)

> **Language:** Simple, clear English  
> **Timing rule:** Every member has **max 2:00 minutes** (~180–220 spoken words at a calm pace).  
> **Order:** Mathias -> Fabiana -> Sergio -> Denise -> Alvaro (+ Live Phone Demo).

---

## 1. Mathias Barrios (`@mbarrios28`) — Problem, Viability & POS / E2E (~1:45 min)

"Hello everyone. I am Mathias Barrios.  
In Peru, over 95% of businesses are microenterprises like market stalls with one to four workers. We interviewed **18 market vendors in Arequipa**. **83%** still use paper notebooks, **67%** fear fake payment screenshots called *yapazos*, and **94%** reject card POS fees of 3% to 4.5% because their profit margin is only 8% to 15%.

To make our project viable, we designed a flat **20 soles per month** subscription under a Peruvian E.I.R.L. and RMT tax regime. Our break-even point is **189 active stalls**, and our 12-month cash flow shows a positive **NPV of +16,420 soles** and an **IRR of 48.6%**.

On the technical side, I built the **Flutter tactile Numpad POS**, the **Fiados (customer credit)** module, and our **end-to-end mobile tests**. All 5 user flows ran on a real Android emulator with **Maestro**, verifying real taps, swipes, and >90% of system features. Thank you."

*(~165 words · ~1:25 min speaking)*

---

## 2. Fabiana Pacheco (`@FabbPP`) — Scope, WBS/EDT, Architecture & Closure (~1:45 min)

"Hi, I am Fabiana Pacheco.  
In project planning, I helped define the **Scope Statement** and our **4-level WBS (EDT)** with 5 phases and 18 work packages—clearly separating what is inside v1.0 from future production integrations like live SUNAT billing.

Following **ADR-01**, we built a **Clean Hexagonal Architecture** on the server and an **Offline-First** strategy on mobile. Why? Because market stalls often lose internet signal. So cash and credit sales are saved locally in an outbox queue and synced automatically with idempotency keys when connection returns.

I also implemented the **SQLite storage layer** and the **Ligo BaaS Sandbox adapter** under Law 29985. Sales money goes straight to each merchant's segregated CCI account—never to our company account—avoiding illegal financial intermediation. Finally, I consolidated our **Project Closure and Acceptance Report**, confirming 20 out of 20 issues closed. Thank you."

*(~155 words · ~1:20 min speaking)*

---

## 3. Sergio Hancco (`@shanccom`) — Estimation (COCOMO II), Quality & Real-Time / RUS (~1:45 min)

"Hello, I am Sergio Hancco.  
For effort planning, we sized the system at **107 Story Points** across 20 issues—around **4.2 KSLOC** total, including generated Flutter and Maestro boilerplate. Using **COCOMO II Post-Architecture** (`2.94 × 4.2^1.10 × 0.92`) gave **13.1 person-months** (~2,000 hours) as an upper parametric bound. Comparing that with our bottom-up agile estimate and hexagonal reuse gave **495 real hours** across 5 developers, setting our **BAC** at **18,400 soles**.

We enforced strict **Quality Criteria**: zero hexagonal violations checked by `arch_test.go`, sub-2-second Go tests, zero Flutter lints, and over 90% E2E coverage. In code, I built the **WebSocket real-time hub**, **stock alerts**, and the **Nuevo RUS Tax Guardian**, alerting the owner at **80%** of the SUNAT limit. Thank you."

*(~160 words · ~1:25 min speaking)*

---

## 4. Denise Huacani (`@DeniseHuacani`) — Risks, Traceability, RBAC & Anti-Fraud (~1:45 min)

"Hi, I am Denise Huacani.  
In project management, I maintained our **Risk Matrix** and **Traceability Matrix**, linking every requirement from the WBS and GitHub issues directly to automated tests.

Our two highest security risks were **R-02** (fake Yape screenshot fraud) and **R-04** (employees seeing the owner's bank balance). To solve **R-02**, every QR code is dynamic and unique. Payment confirmation only happens when our Go server verifies a cryptographic **HMAC-SHA256 webhook signature** in constant time, rejecting any tampered payload with HTTP 401.

To solve **R-04**, I built **Asymmetric RBAC** and **Blind Cash Shift Closing (Arqueo Ciego)**. A clerk can only charge, check stock, and close a shift without seeing expected cash. Both the Flutter UI and the Go API (`403 Forbidden`) block clerks from viewing total balances or withdrawing funds. Thank you."

*(~155 words · ~1:20 min speaking)*

---

## 5. Alvaro Quispe (`@alvaro9rqc`) — Governance, EVM, Change Control & Live Demo (~2:00 min total)

### Part A — Spoken Summary (~0:40 min, ~85 words)
"Hello, I am Alvaro Quispe. We managed the project using a hybrid **PMBOK + Scrumban** approach in **GitHub Project #2**, applying deterministic **CPM (Critical Path Method)** over native `blockedBy` dependencies, plus **BDD** (*Given-When-Then* acceptance criteria in `#2–#5`) validated automatically by Maestro.

During Milestone 2, our schedule dipped (**SPI 0.95**). We approved **CR-01**: migrating to **Go 1.26** and **Flutter 3.50**, extending closure by 4 days to December 14. Note that **AC (17,950 soles)** reflects real hours × valued academic rate (35 soles/hour), not cash spent. We closed on schedule (**SPI 1.00**) and under budget (**CPI 1.03**). Now let's see the live app on my phone."

### Part B — Live Phone Demo Script (`scrcpy` on PC screen, ~1:15 min)
> **Before presenting:** Run `./scripts/run_phone_demo.sh` (or tap `Reiniciar Datos Demo (Idempotente)` on the login screen so everything starts clean every time!).

1. **Asymmetric RBAC (10s):**
   - Tap **`Entrar como Operador (cajero1)`**.
   - Say: *"As a clerk, I only see 4 tabs: Charge, Stock, Fiados, and Cash Shift. There is no Owner balance or withdrawal button."*
2. **Dynamic QR + Anti-Yapazo + WebSocket Green Screen (25s):**
   - Tap **`1` `6` `0`** (`S/ 160.00`) -> tap **`Cobrar con QR Dinámico`**.
   - Say: *"This generates a unique dynamic QR. First, let's simulate a fake screenshot attack."*
   - Tap **`Simular Yapazo (Firma Falsa)`** -> point to red **`BLOQUEADO ANTI-YAPAZO`**.
   - Now tap **`Simular Pago Yape (HMAC Válido)`** -> show instant **`¡PAGO CONFIRMADO!`** green screen via WebSocket -> tap **`Nueva Venta`**.
3. **Offline-First Queue & Blind Shift (20s):**
   - Tap the top-right **green cloud icon** (`Simular Offline`) -> tap **`2` `5`** -> tap **`Efectivo`** -> point to **`Sin conexión · Cola offline: 1`**.
   - Tap the **amber cloud icon** again -> show automatic **`Sincronización completada`**.
   - Tap **`Caja`** -> **`Cerrar Turno (Arqueo Ciego)`** -> **`Confirmar Cierre`** -> show *"monto esperado oculto por RBAC"* -> tap **`Abrir Turno de Caja`** -> **`Abrir Turno`**.
4. **Owner Dashboard, Nuevo RUS 80% & PayOut (20s):**
   - Tap top-right **Logout** -> tap **`Entrar como Titular (titular)`** -> tap **`Dueño`** tab.
   - Point to:
     - **Segregated EEDE CCI & Balance** (`S/ 1,410.00`)
     - **Nuevo RUS Guardian Alert (`80.8%`)** triggered automatically after crossing `S/ 4,000`
     - Tap **`Retirar Fondos (PayOut 24/7)`** -> **`Autorizar Retiro`** -> show balance drop cleanly.
   - End: *"Thank you, we are ready for your questions."*

---

## Quick Q&A Cheat Sheet (If the Professor Asks About Methodology)

1. **COCOMO II (`13.1 PM` vs `495 h`):** *"The 4.2 KSLOC includes generated Flutter/Android/Maestro boilerplate. Our custom logic is ~2.1 KSLOC, so COCOMO II served as an upper parametric bound calibrated against our 107 SP bottom-up estimate (495 h) and hexagonal reuse."*
2. **CPM vs PERT:** *"We applied deterministic CPM over GitHub's native `blockedBy` dependency graph and Roadmap/Gantt—we did not use 3-point probabilistic PERT times (O/M/P)."*
3. **EVM `AC` (`S/ 17,950`):** *"AC is valued effort: real logged hours × academic rate (`S/ 35/h`) plus sandbox expenses, not real cash disbursement."*
4. **RACI & BDD:** *"Every row in our RACI matrix has exactly one Accountable (`A`) owner. BDD refers to the Given-When-Then acceptance criteria in issues `#2–#5`, verified by our 5 Maestro flows and `integration_test`."*
