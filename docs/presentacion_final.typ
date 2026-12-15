#set page(paper: "presentation-16-9", margin: 1.3cm, fill: rgb("#FDF8EE"))
#set text(font: "Lato", size: 14pt, fill: rgb("#1B3B48"), lang: "es")

#let slideHeader(tag, title) = {
  text(size: 10.5pt, weight: "bold", fill: rgb("#D97706"))[#upper(tag)]
  v(0.15em)
  text(size: 22pt, weight: "bold", fill: rgb("#1B3B48"))[#title]
  v(0.5em)
}

// Slide 1: Portada
#page(fill: rgb("#0F1E24"), margin: 1.8cm)[
  #v(1fr)
  #text(size: 12pt, fill: rgb("#F59E0B"), weight: "bold")[UNSA · EPIS · GESTIÓN DE PROYECTOS DE SOFTWARE (2026-B)]
  #v(0.6em)
  #text(size: 30pt, weight: "bold", fill: white)[Micro-ERP Móvil & FinTech para Microcomerciantes]
  #v(0.4em)
  #text(size: 15pt, fill: rgb("#CBD5E1"))[Planificación PMBOK/Scrumban, Estimación COCOMO II, Control EVM, Arquitectura Hexagonal (Go + Flutter) y Verificación E2E]
  #v(1.4fr)
  #line(length: 100%, stroke: 0.5pt + rgb("#334155"))
  #v(0.5em)
  #grid(
    columns: (2fr, 1fr),
    text(size: 11.5pt, fill: rgb("#E2E8F0"))[*Equipo:* Barrios Medina Mathias · Huacani Jara Denise · Hancco Mullisaca Sergio · Pacheco Palo Fabiana · Quispe Condori Alvaro],
    align(right, text(size: 11.5pt, fill: rgb("#F59E0B"))[*Docente:* M.Sc. Jesús M. Silva Fernández \ Diciembre 2026])
  )
]

// Slide 2: Caso, Validación y Viabilidad (P1)
#page[
  #slideHeader("01 / CASO, VALOR Y VIABILIDAD (P1)", "Validación con 18 Comerciantes y Modelo Financiero")
  #grid(
    columns: (1fr, 1fr),
    gutter: 1em,
    rect(fill: rgb("#FAF1DC"), inset: 1.1em, radius: 10pt, width: 100%)[
      #text(weight: "bold", size: 16pt)[Diagnóstico de Campo (Arequipa)]
      #v(0.4em)
      - *83.3%* usa cuadernos físicos para ventas y fiados.
      - *66.7%* teme o sufrió fraude por captura falsa ("yapazo").
      - *77.8%* no delega cobros digitales por privacidad patrimonial.
      - *94.4%* rechaza comisiones POS del *3.2%–4.5%*.
      - *88.9%* desconoce su proximidad a topes del *Nuevo RUS*.
    ],
    rect(fill: rgb("#1B3B48"), inset: 1.1em, radius: 10pt, width: 100%)[
      #text(weight: "bold", size: 16pt, fill: white)[Viabilidad E.I.R.L. + RMT (S/ 20/mes)]
      #v(0.4em)
      #set text(fill: rgb("#E2E8F0"))
      - Ahorro para el puesto: *S/ 422 – S/ 565 / mes* vs. POS/P2M.
      - Custodia EEDE (Ley 29985): *0% intermediación financiera*.
      - Costos fijos: *S/ 2,830/mes* · Margen unitario: *S/ 15/puesto*.
      - Punto de equilibrio: *189 puestos* (alcanzado en Mes 4).
      - Proyección 12 meses (COK 15%): *VAN = +S/ 16,420* · *TIR = 48.6%*.
    ]
  )
]

// Slide 3: Planificación Alcance, EDT, RACI y PERT/CPM (P2)
#page[
  #slideHeader("02 / PLANIFICACIÓN DEL ALCANCE Y CRONOGRAMA (P2)", "EDT de 4 Niveles, Matriz RACI y Ruta Crítica PERT/CPM")
  #grid(
    columns: (1.05fr, 1fr),
    gutter: 1em,
    rect(fill: white, stroke: 0.8pt + rgb("#E7DEC8"), inset: 1em, radius: 10pt, width: 100%)[
      *EDT (5 Ramas · 18 Paquetes) y Ruta Crítica:*
      - `1.1` Gestión PMBOK, EVM & Project #2
      - `1.2` BDD y Dominio Core (`#2`–`#10`)
      - `1.3` FinTech BaaS, QR, HMAC & WS (`#11`–`#13`,`#18`)
      - `1.4` Flutter POS, Offline & RBAC (`#14`–`#16`,`#19`)
      - `1.5` Guardián RUS, QA Maestro & Cierre (`#17,#20,#21`)
      #v(0.3em)
      *Ruta Crítica (Holgura = 0 d):*
      `BDD → ADR-01 → Dominio → Ligo → QR → HMAC → WS → Maestro E2E → Cierre`
    ],
    rect(fill: white, stroke: 0.8pt + rgb("#E7DEC8"), inset: 1em, radius: 10pt, width: 100%)[
      *Matriz RACI Resumida (Equipo de 5):*
      #v(0.3em)
      #set text(size: 10.5pt)
      #table(
        columns: (1.5fr, 0.7fr, 0.7fr, 0.7fr, 0.7fr, 0.7fr),
        inset: 5pt,
        stroke: 0.4pt + rgb("#CBD5E1"),
        table.header([*Área*], [*Alv*], [*Den*], [*Ser*], [*Mat*], [*Fab*]),
        [PMBOK / EVM], [*A/R*], [C], [C], [C], [C],
        [Dominio / Core], [*A/R*], [R], [R], [R], [R],
        [BaaS / HMAC / WS], [R], [*R*], [*R*], [I], [*R*],
        [Flutter / Offline], [R], [R], [C], [*R*], [*R*],
        [RUS / QA / Cierre], [C], [C], [*R*], [*R*], [*A/R*],
      )
    ]
  )
]

// Slide 4: Estimación COCOMO II, Métricas de Calidad y Riesgos (P2)
#page[
  #slideHeader("03 / ESTIMACIÓN, CALIDAD Y RIESGOS (P2)", "COCOMO II, Presupuesto BAC, Umbrales QA y Matriz de Riesgos")
  #grid(
    columns: (1fr, 1.15fr),
    gutter: 1em,
    rect(fill: rgb("#FAF1DC"), inset: 1em, radius: 10pt, width: 100%)[
      *COCOMO II & Presupuesto (`BAC = S/ 18,400`):*
      - Alcance: *107 Story Points* (`20 issues`, ~`4.2 KSLOC`).
      - Fórmula: `PM = 2.94 × (4.2)^1.10 × 0.92 ≈ 13.1 PM` tradicional, comprimido a *4.5 sem / 495 h* (`99 h/persona`).
      - Desglose: Ingeniería `S/ 15,750` + Gestión `S/ 1,575` + Infra `S/ 275` + Contingencia `S/ 800`.
      #v(0.3em)
      *Criterios de Calidad Medidos:*
      - `0` violaciones hexagonales (`arch_test.go`).
      - `go test -race` en *1.15 s* (`6/6` suites).
      - `0` lints Flutter, `0` overflows a `340 px`, `>= 90%` E2E.
    ],
    rect(fill: white, stroke: 0.8pt + rgb("#E7DEC8"), inset: 1em, radius: 10pt, width: 100%)[
      *Matriz de Riesgos Prioritarios:*
      #v(0.3em)
      #set text(size: 10.5pt)
      #table(
        columns: (0.6fr, 1.5fr, 0.5fr, 1.7fr),
        inset: 5pt,
        stroke: 0.4pt + rgb("#CBD5E1"),
        table.header([*ID*], [*Riesgo*], [*Sev*], [*Mitigación Implementada*]),
        [R-01], [Lentitud stack web/móvil], [16], [CR-01: Go 1.26 + Flutter 3.50],
        [R-02], [Fraude "yapazo"], [15], [Firma HMAC-SHA256 + idempotencia],
        [R-03], [Caída señal en puesto], [16], [Cola Offline-First + `/sync/batch`],
        [R-04], [Exposición de saldo], [15], [RBAC `403` + UI sin pestaña Dueño],
        [R-05], [Flakiness E2E móvil], [12], [`ValueKey` + Maestro en Android],
        [R-06], [Tope Nuevo RUS], [12], [Guardián automático al `80%`],
      )
    ]
  )
]

// Slide 5: Ejecución y Control EVM + CR-01 + Evidencias GitHub Project (P3)
#page[
  #slideHeader("04 / EJECUCIÓN Y CONTROL (P3)", "Valor Ganado (EVM), Cambio CR-01 y Evidencia en GitHub Project #2")
  #grid(
    columns: (1.05fr, 1fr),
    gutter: 1em,
    [
      #set text(size: 10.5pt)
      #table(
        columns: (1.3fr, 0.7fr, 0.7fr, 0.7fr, 0.6fr, 0.6fr),
        inset: 5pt,
        stroke: 0.4pt + rgb("#CBD5E1"),
        table.header([*Hito*], [*PV*], [*EV*], [*AC*], [*SPI*], [*CPI*]),
        [H1: BDD & ADR], [4,127], [4,127], [3,950], [1.00], [1.04],
        [H2: Core Dominio], [7,566], [7,200], [7,450], [0.95], [0.97],
        [H3: FinTech HMAC], [12,037], [11,500], [11,900], [0.96], [0.97],
        [H4: App Flutter], [16,508], [15,820], [16,200], [0.96], [0.98],
        [*H5: Cierre (14 Dic)*], [*18,400*], [*18,400*], [*17,950*], [*1.00*], [*1.03*],
      )
      #v(0.4em)
      #rect(fill: rgb("#FEF3C7"), inset: 0.8em, radius: 8pt, width: 100%)[
        #set text(size: 10.5pt)
        *CR-01 (24 Nov):* Adopción Go 1.26 + Flutter + Maestro (`+4 días`, ahorro `-S/ 450`). \
        *AC-01:* Sync `20/20` issues + dependencias nativas `blockedBy`. \
        *AC-02:* Fix overflow `7.1 px` en KYC tras prueba en celular real.
      ]
    ],
    [
      #image("../informe/src/img/crono.png", width: 100%)
      #v(0.2em)
      #align(center, text(size: 9.5pt, fill: rgb("#5B6B73"))[GitHub Project #2: Roadmap / Gantt con fechas y dependencias `blockedBy`])
    ]
  )
]

// Slide 6: Producto Funcional, Tablero & Verificación E2E (P5)
#page[
  #slideHeader("05 / PRODUCTO, TRAZABILIDAD Y CIERRE (P5)", "Arquitectura Hexagonal, Tablero 20/20 Done y Verificación E2E")
  #grid(
    columns: (1fr, 1fr),
    gutter: 0.9em,
    rect(fill: rgb("#FAF1DC"), inset: 0.8em, radius: 8pt, width: 100%)[
      #set text(size: 11.5pt)
      *Funcionalidades >= 90% Operativas:*
      - Onboarding KYC → CCI EEDE + Numpad POS + *QR Dinámico & Anti-Yapazo*.
      - Confirmación verde *WebSocket* + *Cola Offline* + *Arqueo Ciego*.
      - Inventario, Fiados, *Guardián Nuevo RUS 80%* y *Reiniciar Demo*.
    ],
    rect(fill: rgb("#1B3B48"), inset: 0.8em, radius: 8pt, width: 100%)[
      #set text(fill: white, size: 11.5pt)
      *Verificación y Cierre:*
      - Backend Go `6/6` `-race` (`1.15 s`) · Flutter `analyze` `0` issues + `4/4` tests.
      - *Maestro 2.14 Android (`Pixel8`): `5/5` flujos PASS (`2m 34s`)* + CI verde.
      - Demo USB-C en vivo (`scrcpy` + `2409BRN2CL`).
    ]
  )
  #v(0.5em)
  #grid(
    columns: (1fr, 1fr),
    gutter: 0.9em,
    image("../informe/src/img/tabla.png", width: 100%, height: 48%, fit: "contain"),
    image("../informe/src/img/kanban.png", width: 100%, height: 48%, fit: "contain"),
  )
]

// Slide 7: Contribución del Equipo (P6-P8)
#page[
  #slideHeader("06 / CONTRIBUCIÓN INDIVIDUAL (P6–P8)", "Aportes Trazables en GitHub, Indicadores y Defensa")
  #set text(size: 11pt)
  #table(
    columns: (1.5fr, 1.1fr, 2.5fr),
    inset: 7pt,
    stroke: 0.5pt + rgb("#CBD5E1"),
    table.header([*Integrante*], [*Issues / EDT*], [*Gestión, Implementación e Indicador Verificable*]),
    [Mathias Barrios (`@mbarrios28`)], [`#5, #10, #14, #17`], [Validación 18 comerciantes, viabilidad (`VAN +S/16,420`), Numpad POS, Fiados y 5 flujos E2E Maestro.],
    [Fabiana Pacheco (`@FabbPP`)], [`#6, #11, #15, #21`], [Alcance/EDT, ADR Hexagonal, Cliente Ligo BaaS, SQLite/LocalStore, Acta de Cierre.],
    [Sergio Hancco (`@shanccom`)], [`#4, #9, #13, #20`], [COCOMO II (`BAC S/18,400`), Métricas QA, Hub WebSocket `<100ms`, Stock y Guardián RUS 80%.],
    [Denise Huacani (`@DeniseHuacani`)], [`#3, #8, #12, #19`], [Riesgos (`R-01..R-06`), Trazabilidad, HMAC-SHA256, RBAC `OWNER/CLERK` (`100% 401/403`) y Arqueo Ciego.],
    [Alvaro Quispe (`@alvaro9rqc`)], [`#2, #7, #16, #18`], [Project #2 (`blockedBy`), EVM (`SPI 1.00`, `CPI 1.03`), `CR-01`, Dominio Go, QR Dinámico, Sync y Demo en Vivo.],
  )
]
