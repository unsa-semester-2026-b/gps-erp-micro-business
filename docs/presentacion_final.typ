#set page(paper: "presentation-16-9", margin: 1.2cm, fill: rgb("#FDF8EE"))
#set text(font: "Lato", size: 13.5pt, fill: rgb("#1B3B48"), lang: "es")

#let slideHeader(tag, title) = {
  text(size: 10pt, weight: "bold", fill: rgb("#D97706"))[#upper(tag)]
  v(0.1em)
  text(size: 21pt, weight: "bold", fill: rgb("#1B3B48"))[#title]
  v(0.4em)
}

// Slide 1: Portada
#page(fill: rgb("#0F1E24"), margin: 1.8cm)[
  #v(1fr)
  #text(size: 12pt, fill: rgb("#F59E0B"), weight: "bold")[UNSA · EPIS · GESTIÓN DE PROYECTOS DE SOFTWARE (2026-B)]
  #v(0.6em)
  #text(size: 30pt, weight: "bold", fill: white)[Micro-ERP Móvil & FinTech para Microcomerciantes]
  #v(0.4em)
  #text(size: 15pt, fill: rgb("#CBD5E1"))[Planificación PMBOK/Scrumban, Grafo CPM, COCOMO II vs. Bottom-Up, EVM, Arquitectura Hexagonal y E2E Android]
  #v(1.4fr)
  #line(length: 100%, stroke: 0.5pt + rgb("#334155"))
  #v(0.5em)
  #grid(
    columns: (2fr, 1fr),
    text(size: 11.5pt, fill: rgb("#E2E8F0"))[*Equipo:* Barrios Medina Mathias · Huacani Jara Denise · Hancco Mullisaca Sergio · Pacheco Palo Fabiana · Quispe Condori Alvaro],
    align(right, text(size: 11.5pt, fill: rgb("#F59E0B"))[*Docente:* M.Sc. Jesús M. Silva Fernández \ Diciembre 2026])
  )
]

// Slide 2: Caso, Validación y Viabilidad Financiera (P1)
#page[
  #slideHeader("01 / CASO, VALOR Y VIABILIDAD (P1)", "Validación con 18 Comerciantes y Viabilidad Financiera")
  #grid(
    columns: (0.85fr, 1.35fr),
    gutter: 1em,
    rect(fill: rgb("#FAF1DC"), inset: 1em, radius: 10pt, width: 100%)[
      #set text(size: 12pt)
      #text(weight: "bold", size: 15pt)[Diagnóstico de Campo (Arequipa)]
      #v(0.35em)
      - *83.3%* usa cuadernos físicos para ventas y fiados.
      - *66.7%* teme o sufrió fraude por captura falsa (*"yapazo"*).
      - *77.8%* no delega cobros por privacidad patrimonial.
      - *94.4%* rechaza tasas POS del *3.2%–4.5%*.
      - *88.9%* desconoce su tope mensual *Nuevo RUS*.
      #v(0.4em)
      #rect(fill: rgb("#1B3B48"), inset: 0.7em, radius: 6pt, width: 100%)[
        #set text(fill: white, size: 10.5pt)
        *Modelo Legal:* E.I.R.L. + RMT · Custodia segregada EEDE (Ley 29985, *0% intermediación*).
      ]
    ],
    [
      #image("diagrams/01_viability_chart.svg", width: 100%)
    ]
  )
]

// Slide 3: Alcance, EDT, RACI (1 A por fila) y Grafo CPM Determinístico (P2)
#page[
  #slideHeader("02 / PLANIFICACIÓN DEL ALCANCE Y CRONOGRAMA (P2)", "Grafo CPM Determinístico (blockedBy) y Matriz RACI")
  #align(center, image("diagrams/02_wbs_cpm_graph.svg", height: 42%, fit: "contain"))
  #v(0.2em)
  #grid(
    columns: (0.85fr, 1.35fr),
    gutter: 0.8em,
    rect(fill: rgb("#FAF1DC"), inset: 0.6em, radius: 8pt, width: 100%)[
      #set text(size: 9.5pt)
      *EDT (5 Ramas · 18 Paquetes) & CPM:* \
      Se aplicó *CPM determinístico* sobre `blockedBy` de GitHub (`Holgura = 0d` crítica; `1–3d` paralelas). *BDD:* criterios *Dado–Cuando–Entonces* (`#2–#5`) validados por Maestro + `integration_test`.
    ],
    rect(fill: white, stroke: 0.8pt + rgb("#E7DEC8"), inset: 0.55em, radius: 8pt, width: 100%)[
      #set text(size: 9pt)
      *Matriz RACI (1 único `A` Aprobador por fila):*
      #v(0.15em)
      #table(
        columns: (2.4fr, 0.55fr, 0.5fr, 0.5fr, 0.5fr, 0.5fr),
        inset: 3pt,
        stroke: 0.4pt + rgb("#CBD5E1"),
        table.header([*Paquete / Área*], [*Alv*], [*Den*], [*Ser*], [*Mat*], [*Fab*]),
        [1.1 PMBOK, EVM & Project \#2], [*A/R*], [C], [C], [C], [C],
        [1.2 BDD, ADR & Dominio], [*A/R*], [R], [R], [R], [R],
        [1.3 Ligo BaaS, QR, HMAC, WS], [R], [*A/R*], [R], [I], [R],
        [1.4 Flutter POS, Offline, RBAC], [R], [R], [C], [*A/R*], [R],
        [1.5 RUS, QA Maestro & Cierre], [C], [C], [R], [R], [*A/R*],
      )
    ]
  )
]

// Slide 4: COCOMO II vs Bottom-Up, Calidad y Riesgos (P2)
#page[
  #slideHeader("03 / ESTIMACIÓN, CALIDAD Y RIESGOS (P2)", "COCOMO II (Cota Superior) vs. Bottom-Up y Matriz de Riesgos")
  #grid(
    columns: (1.15fr, 1fr),
    gutter: 1em,
    [
      #image("diagrams/03_cocomo_vs_bottomup.svg", width: 100%)
    ],
    rect(fill: white, stroke: 0.8pt + rgb("#E7DEC8"), inset: 0.9em, radius: 10pt, width: 100%)[
      #set text(size: 10.5pt)
      *Matriz de Riesgos Prioritarios (`Prob × Imp`):*
      #v(0.3em)
      #table(
        columns: (0.55fr, 1.4fr, 0.45fr, 1.6fr),
        inset: 5pt,
        stroke: 0.4pt + rgb("#CBD5E1"),
        table.header([*ID*], [*Riesgo*], [*Sev*], [*Mitigación Aplicada*]),
        [R-01], [Lentitud stack JS], [16], [CR-01: Go 1.26 + Flutter],
        [R-02], [Fraude "yapazo"], [15], [HMAC-SHA256 + idempot.],
        [R-03], [Sin señal en puesto], [16], [Cola Offline + `/sync/batch`],
        [R-04], [Exposición de saldo], [15], [RBAC `403` + UI asimétrica],
        [R-05], [Flakiness E2E móvil], [12], [`ValueKey` + Maestro 2.14],
        [R-06], [Tope Nuevo RUS], [12], [Guardián alerta al `80%`],
      )
    ]
  )
]

// Slide 5: Ejecución y Control EVM + CR-01 (P3)
#page[
  #slideHeader("04 / EJECUCIÓN Y CONTROL (P3)", "Curva S de Valor Ganado (EVM) y Solicitud de Cambio CR-01")
  #grid(
    columns: (1.15fr, 1fr),
    gutter: 1em,
    [
      #image("diagrams/04_evm_chart.svg", width: 100%)
    ],
    [
      #set text(size: 10.5pt)
      #table(
        columns: (1.2fr, 0.7fr, 0.7fr, 0.7fr, 0.6fr, 0.6fr),
        inset: 5pt,
        stroke: 0.4pt + rgb("#CBD5E1"),
        table.header([*Hito*], [*PV*], [*EV*], [*AC*], [*SPI*], [*CPI*]),
        [H1: BDD/ADR], [4,127], [4,127], [3,950], [1.00], [1.04],
        [H2: Dominio], [7,566], [7,200], [7,450], [0.95], [0.97],
        [H3: FinTech], [12,037], [11,500], [11,900], [0.96], [0.97],
        [H4: Flutter], [16,508], [15,820], [16,200], [0.96], [0.98],
        [*H5: Cierre*], [*18,400*], [*18,400*], [*17,950*], [*1.00*], [*1.03*],
      )
      #v(0.4em)
      #rect(fill: rgb("#FEF3C7"), inset: 0.8em, radius: 8pt, width: 100%)[
        #set text(size: 10pt)
        *Nota AC:* Costo valorizado (`horas reales × S/ 35/h + gastos`), no caja real. \
        *CR-01 (24/11):* Adopción Go 1.26 + Flutter + Maestro (`+4d`, `-S/ 450`). \
        *AC-01:* Sync `20/20` issues + `blockedBy` · *AC-02:* Fix overflow `7.1px`.
      ]
    ]
  )
]

// Slide 6: Diapositiva Especial — Evidencia GitHub Project #2 (P3)
#page(fill: rgb("#0F1E24"))[
  #text(size: 10pt, weight: "bold", fill: rgb("#F59E0B"))[04B / EVIDENCIA DE GESTIÓN EN GITHUB PROJECT \#2]
  #v(0.1em)
  #text(size: 18.5pt, weight: "bold", fill: white)[Tablero Completo: Vista Tabla, Kanban (20/20 Done) y Roadmap Gantt]
  #v(0.3em)
  #grid(
    columns: (1fr, 1.25fr),
    gutter: 0.8em,
    [
      #image("../informe/src/img/tabla.png", width: 100%, height: 36%, fit: "contain")
      #v(0.2em)
      #image("../informe/src/img/kanban.png", width: 100%, height: 36%, fit: "contain")
    ],
    [
      #image("../informe/src/img/crono.png", width: 100%, height: 74%, fit: "contain")
    ]
  )
]

// Slide 7: Arquitectura Hexagonal (Diagrama del Hexágono) (P5)
#page[
  #slideHeader("05 / ARQUITECTURA HEXAGONAL (P5)", "Aislamiento de Dominio, Puertos, Adaptadores y Bucle Anti-Fraude")
  #image("diagrams/05_hexagonal_arch.svg", width: 100%)
]

// Slide 8: Diapositiva Especial — Capturas Reales de la App Android (P5)
#page(fill: rgb("#0F1E24"))[
  #text(size: 10pt, weight: "bold", fill: rgb("#10B981"))[05B / EVIDENCIA DE PRODUCTO REAL EN ANDROID (PIXEL8 & 2409BRN2CL)]
  #v(0.1em)
  #text(size: 20pt, weight: "bold", fill: white)[Flujo E2E: RBAC Operador → QR Dinámico → Verde WebSocket → Dueño RUS 80%]
  #v(0.4em)
  #grid(
    columns: (1fr, 1fr, 1fr, 1fr),
    gutter: 0.8em,
    [
      #image("../e2e/screenshots/01_clerk_rbac_pos.png", width: 100%, height: 74%, fit: "contain")
      #align(center, text(size: 10pt, fill: rgb("#CBD5E1"))[1. RBAC Operador (4 tabs)])
    ],
    [
      #image("../e2e/screenshots/02_dynamic_qr.png", width: 100%, height: 74%, fit: "contain")
      #align(center, text(size: 10pt, fill: rgb("#CBD5E1"))[2. QR Dinámico + Sandbox])
    ],
    [
      #image("../e2e/screenshots/03_green_confirmation.png", width: 100%, height: 74%, fit: "contain")
      #align(center, text(size: 10pt, fill: rgb("#10B981"))[3. Confirmación WS HMAC])
    ],
    [
      #image("../e2e/screenshots/04_owner_rus_alert.png", width: 100%, height: 74%, fit: "contain")
      #align(center, text(size: 10pt, fill: rgb("#F59E0B"))[4. Dueño EEDE & RUS 80.8%])
    ]
  )
]

// Slide 9: Trazabilidad, Verificación y Cierre (P5)
#page[
  #slideHeader("06 / TRAZABILIDAD, VERIFICACIÓN Y CIERRE (P5)", "Cumplimiento >= 90% de Funcionalidad y Pruebas Reproducibles")
  #grid(
    columns: (1.2fr, 1fr),
    gutter: 1em,
    rect(fill: white, stroke: 0.8pt + rgb("#E7DEC8"), inset: 0.8em, radius: 10pt, width: 100%)[
      #set text(size: 10.5pt)
      *Trazabilidad BDD → Código → Prueba:*
      #v(0.25em)
      #table(
        columns: (1.3fr, 0.7fr, 1.4fr),
        inset: 4.5pt,
        stroke: 0.4pt + rgb("#CBD5E1"),
        table.header([*Capacidad*], [*Issues*], [*Verificación*]),
        [Onboarding KYC + RBAC], [`#2, #19`], [`TestFullAPIRBAC`, Maestro `01`],
        [Numpad + QR + HMAC + WS], [`#3,#12,#13,#18`], [`TestWebhookHMAC`, Maestro `02`],
        [Stock + Fiados + Abonos], [`#4,#5,#9,#10`], [`TestProductStock`, Maestro `03`],
        [Offline Sync + Arqueo Ciego], [`#8,#15,#16`], [`TestBlindShift`, Maestro `04`],
        [Guardián RUS + PayOut], [`#20`], [`TestNuevoRUS`, Maestro `05`],
      )
    ],
    rect(fill: rgb("#1B3B48"), inset: 1em, radius: 10pt, width: 100%)[
      #set text(fill: white, size: 12pt)
      *Resultados de Cierre (`5/5` Milestones):*
      #v(0.4em)
      - *Go 1.26:* `6/6` suites `-race` en *1.15 s* (`0` violaciones `arch_test`).
      - *Flutter 3.50:* `0` lints, `4/4` unit/widget tests, `integration_test` (`30 s`).
      - *Maestro 2.14 Android:* *`5/5` flujos PASS* en `Pixel8` (`2m 34s`).
      - *CI/CD:* GitHub Actions en verde.
      - *Demo Expo:* Botón *"Reiniciar Datos Demo"* + `scrcpy` USB-C idempotente.
    ]
  )
]

// Slide 10: Contribución del Equipo (P6-P8)
#page[
  #slideHeader("07 / CONTRIBUCIÓN INDIVIDUAL (P6–P8)", "Responsabilidad Trazable, Indicadores y Defensa")
  #set text(size: 11pt)
  #table(
    columns: (1.5fr, 1.1fr, 2.5fr),
    inset: 7pt,
    stroke: 0.5pt + rgb("#CBD5E1"),
    table.header([*Integrante*], [*Issues / EDT*], [*Gestión, Implementación e Indicador Verificable*]),
    [Mathias Barrios (`@mbarrios28`)], [`#5, #10, #14, #17`], [Validación 18 comerciantes, viabilidad (`VAN +S/16,420`), Numpad POS, Fiados y 5 flujos E2E Maestro.],
    [Fabiana Pacheco (`@FabbPP`)], [`#6, #11, #15, #21`], [Alcance/EDT, ADR Hexagonal, Cliente Ligo BaaS, SQLite/LocalStore, Acta de Cierre.],
    [Sergio Hancco (`@shanccom`)], [`#4, #9, #13, #20`], [COCOMO II vs. 495h (`BAC S/18,400`), Métricas QA, Hub WebSocket `<100ms`, Stock y Guardián RUS 80%.],
    [Denise Huacani (`@DeniseHuacani`)], [`#3, #8, #12, #19`], [Riesgos (`R-01..R-06`), Trazabilidad, HMAC-SHA256, RBAC `OWNER/CLERK` (`100% 401/403`) y Arqueo Ciego.],
    [Alvaro Quispe (`@alvaro9rqc`)], [`#2, #7, #16, #18`], [Project #2 (`blockedBy` CPM), EVM (`SPI 1.00`, `CPI 1.03`), `CR-01`, Dominio Go, QR, Sync y Demo en Vivo.],
  )
]
