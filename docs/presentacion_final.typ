#set page(paper: "presentation-16-9", margin: 1.5cm, fill: rgb("#FDF8EE"))
#set text(font: "Lato", size: 15pt, fill: rgb("#1B3B48"), lang: "es")

#let slideHeader(tag, title) = {
  text(size: 11pt, weight: "bold", fill: rgb("#D97706"))[#upper(tag)]
  v(0.2em)
  text(size: 24pt, weight: "bold", fill: rgb("#1B3B48"))[#title]
  v(0.6em)
}

// Slide 1: Portada
#page(fill: rgb("#0F1E24"), margin: 2cm)[
  #v(1fr)
  #text(size: 12pt, fill: rgb("#F59E0B"), weight: "bold")[UNSA · EPIS · GESTIÓN DE PROYECTOS DE SOFTWARE (2026-B)]
  #v(0.6em)
  #text(size: 32pt, weight: "bold", fill: white)[Micro-ERP Móvil & FinTech para Microcomerciantes]
  #v(0.5em)
  #text(size: 16pt, fill: rgb("#CBD5E1"))[Gestión Híbrida PMBOK/Scrumban, Arquitectura Hexagonal en Go 1.26 + Flutter 3.50 y Verificación E2E Anti-Fraude]
  #v(1.5fr)
  #line(length: 100%, stroke: 0.5pt + rgb("#334155"))
  #v(0.6em)
  #grid(
    columns: (2fr, 1fr),
    text(size: 12pt, fill: rgb("#E2E8F0"))[*Equipo:* Barrios Medina Mathias · Huacani Jara Denise · Hancco Mullisaca Sergio · Pacheco Palo Fabiana · Quispe Condori Alvaro],
    align(right, text(size: 12pt, fill: rgb("#F59E0B"))[*Docente:* M.Sc. Jesús M. Silva Fernández \ Diciembre 2026])
  )
]

// Slide 2: Problema, Validación y Viabilidad (P1)
#page[
  #slideHeader("01 / CASO, VALOR Y VIABILIDAD (P1)", "Diagnóstico con 18 Comerciantes y Modelo Financiero")
  #grid(
    columns: (1fr, 1fr),
    gutter: 1.2em,
    rect(fill: rgb("#FAF1DC"), inset: 1.2em, radius: 10pt, width: 100%)[
      #text(weight: "bold", size: 17pt)[Validación de Campo (Arequipa)]
      #v(0.5em)
      - *83.3%* usa cuadernos físicos para ventas y fiados.
      - *66.7%* sufrió o teme fraude por captura falsa ("yapazo").
      - *77.8%* no delega cobros digitales por privacidad de su cuenta.
      - *94.4%* rechaza tasas POS de *3.2%–4.5%*.
    ],
    rect(fill: rgb("#1B3B48"), inset: 1.2em, radius: 10pt, width: 100%)[
      #text(weight: "bold", size: 17pt, fill: white)[Viabilidad SaaS (Tarifa S/ 20/mes)]
      #v(0.5em)
      #set text(fill: rgb("#E2E8F0"))
      - Ahorro cliente: *S/ 422 – S/ 565 / mes* vs. POS/P2M.
      - Estructura legal: *E.I.R.L. + RMT* + cuentas segregadas EEDE (0% intermediación).
      - Punto de equilibrio: *189 puestos activos*.
      - Proyección 12 meses: *VAN = +S/ 16,420* · *TIR = 48.6%*.
    ]
  )
]

// Slide 3: Planificación (P2)
#page[
  #slideHeader("02 / PLANIFICACIÓN INTEGRADA (P2)", "EDT de 4 Niveles, Ruta Crítica, Riesgos y GitHub Projects")
  #grid(
    columns: (1.1fr, 1fr),
    gutter: 1.2em,
    rect(fill: white, stroke: 0.8pt + rgb("#E7DEC8"), inset: 1.1em, radius: 10pt, width: 100%)[
      *Línea Base del Proyecto:*
      - *5 Hitos* · *20 Issues* (`107 Story Points`) · *BAC = S/ 18,400*.
      - *Ruta Crítica (PERT/CPM):* BDD → ADR-01 → Dominio → Ligo KYC → QR Dinámico → Webhook HMAC → WebSocket → QA Maestro → Cierre.
      - *Gobernanza:* GitHub Project #2 (Table, Board, Roadmap/Gantt) + *Dependencias Nativas `blockedBy`* + Matriz RACI.
    ],
    rect(fill: white, stroke: 0.8pt + rgb("#E7DEC8"), inset: 1.1em, radius: 10pt, width: 100%)[
      *Top Riesgos Mitigados:*
      - *R-01 (Alta):* Lentitud stack → Cambio a *Go 1.26* (`<1s` tests).
      - *R-02 (Alta):* Fraude "yapazo" → Firma *HMAC-SHA256* + idempotencia.
      - *R-03 (Alta):* Caída de red → Cola *Offline-First* (`/sync/batch`).
      - *R-04 (Alta):* Exposición de saldo → *RBAC Asimétrico* en UI y API (`403`).
    ]
  )
]

// Slide 4: Ejecución y Control EVM + CR-01 (P3)
#page[
  #slideHeader("03 / EJECUCIÓN Y CONTROL (P3)", "Seguimiento EVM Plan-Real y Cambio Controlado CR-01")
  #table(
    columns: (1.5fr, 1fr, 1fr, 1fr, 0.8fr, 0.8fr),
    inset: 8pt,
    stroke: 0.5pt + rgb("#CBD5E1"),
    table.header([*Hito*], [*PV (S/)*], [*EV (S/)*], [*AC (S/)*], [*SPI*], [*CPI*]),
    [H1: BDD & ADR (18 Nov)], [4,127], [4,127], [3,950], [1.00], [1.04],
    [H2: Core Dominio (24 Nov)], [7,566], [7,200], [7,450], [0.95], [0.97],
    [H3: FinTech & HMAC (30 Nov)], [12,037], [11,500], [11,900], [0.96], [0.97],
    [H4: App Flutter (06 Dic)], [16,508], [15,820], [16,200], [0.96], [0.98],
    [*H5: Cierre & E2E (14 Dic)*], [*18,400*], [*18,400*], [*17,950*], [*1.00*], [*1.03*],
  )
  #v(0.6em)
  #rect(fill: rgb("#FEF3C7"), inset: 1em, radius: 8pt, width: 100%)[
    *Solicitud de Cambio CR-01 (24 Nov):* Adopción de Go 1.26 + Flutter 3.50 + E2E Maestro Android (`+4 días`, ahorro `-S/ 450` respecto al BAC).
  ]
]

// Slide 5: Arquitectura & Producto Real (P5)
#page[
  #slideHeader("04 / ARQUITECTURA Y PRODUCTO (P5)", "Clean Architecture en Go 1.26 + Flutter 3.50 Offline-First")
  #grid(
    columns: (1fr, 1fr),
    gutter: 1.2em,
    rect(fill: rgb("#FAF1DC"), inset: 1.1em, radius: 10pt, width: 100%)[
      *Módulos Operativos (>=90% Funcional):*
      - Numpad POS Táctil + Carrito Rápido.
      - QR Dinámico + Webhook HMAC + Push WebSocket (Pantalla Verde).
      - Inventario + Alertas Stock Mínimo.
      - Cuentas Corrientes ("Fiados") + Abonos.
      - Turno de Caja con *Arqueo Ciego*.
      - *Guardián Nuevo RUS* (Alerta al 80%: S/ 4,000 / S/ 6,400) + PayOut PIN.
    ],
    rect(fill: rgb("#1B3B48"), inset: 1.1em, radius: 10pt, width: 100%)[
      #set text(fill: white)
      *Calidad y Verificación Automatizada:*
      - `go test -race`: *6/6 suites PASS* (incl. `arch_test.go` hexagonal).
      - `flutter analyze`: *0 issues*; `flutter test`: *3/3 PASS*.
      - `integration_test` nativo + *5 flujos E2E Maestro 2.14* sobre emulador Android `Pixel8` (tap, swipe, scroll, offline sync, anti-yapazo).
    ]
  )
]

// Slide 6: Contribución Individual (P6-P8)
#page[
  #slideHeader("05 / CONTRIBUCIÓN DEL EQUIPO (P6–P8)", "Responsabilidad Trazable por Integrante")
  #table(
    columns: (1.5fr, 1.2fr, 2.3fr),
    inset: 8pt,
    stroke: 0.5pt + rgb("#CBD5E1"),
    table.header([*Integrante*], [*Issues / EDT*], [*Módulos & Indicadores Propios*]),
    [Alvaro Quispe (`@alvaro9rqc`)], [`#2, #7, #16, #18`], [Dominio puro, QR Dinámico, Sync Offline, CI/CD, EVM (`0` violaciones `arch_test`).],
    [Fabiana Pacheco (`@FabbPP`)], [`#6, #11, #15, #21`], [ADR Hexagonal, Cliente Ligo BaaS, SQLite/LocalStore, Acta de Cierre.],
    [Denise Huacani (`@DeniseHuacani`)], [`#3, #8, #12, #19`], [Webhook HMAC-SHA256, RBAC `OWNER/CLERK`, Arqueo Ciego (`100%` bloqueo `401/403`).],
    [Sergio Hancco (`@shanccom`)], [`#4, #9, #13, #20`], [WebSocket Hub `<100ms`, Stock/Alertas, Guardián Nuevo RUS 80%.],
    [Mathias Barrios (`@mbarrios28`)], [`#5, #10, #14, #17`], [Numpad POS Flutter, Fiados, Flujos Maestro Android & Viabilidad (`VAN +S/ 16,420`).],
  )
]
