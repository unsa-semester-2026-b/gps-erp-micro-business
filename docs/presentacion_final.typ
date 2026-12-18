#set page(paper: "presentation-16-9", margin: 1.2cm, fill: rgb("#FDF8EE"))
#set text(font: "Lato", size: 13.5pt, fill: rgb("#1B3B48"), lang: "en")

#let slideHeader(tag, title) = {
  text(size: 10pt, weight: "bold", fill: rgb("#D97706"))[#upper(tag)]
  v(0.1em)
  text(size: 21pt, weight: "bold", fill: rgb("#1B3B48"))[#title]
  v(0.4em)
}

// Slide 1: Cover
#page(fill: rgb("#0F1E24"), margin: 1.8cm)[
  #v(1fr)
  #text(size: 12pt, fill: rgb("#F59E0B"), weight: "bold")[UNSA · EPIS · SOFTWARE PROJECT MANAGEMENT (2026-B)]
  #v(0.6em)
  #text(size: 30pt, weight: "bold", fill: white)[Mobile Micro-ERP & FinTech for Micro-Merchants]
  #v(0.4em)
  #text(size: 15pt, fill: rgb("#CBD5E1"))[PMBOK/Scrumban Planning, CPM Graph, COCOMO II vs. Bottom-Up, EVM, Hexagonal Architecture & Android E2E]
  #v(1.4fr)
  #line(length: 100%, stroke: 0.5pt + rgb("#334155"))
  #v(0.5em)
  #grid(
    columns: (2fr, 1fr),
    text(size: 11.5pt, fill: rgb("#E2E8F0"))[*Team:* Barrios Medina Mathias · Huacani Jara Denise · Hancco Mullisaca Sergio · Pacheco Palo Fabiana · Quispe Condori Alvaro],
    align(right, text(size: 11.5pt, fill: rgb("#F59E0B"))[*Instructor:* M.Sc. Jesús M. Silva Fernández \ December 2026])
  )
]

// Slide 2: Case, Validation & Financial Viability (P1)
#page[
  #slideHeader("01 / CASE, VALUE & VIABILITY (P1)", "Validation with 18 Vendors & Financial Viability")
  #grid(
    columns: (0.85fr, 1.35fr),
    gutter: 1em,
    rect(fill: rgb("#FAF1DC"), inset: 1em, radius: 10pt, width: 100%)[
      #set text(size: 12pt)
      #text(weight: "bold", size: 15pt)[Field Diagnosis (Arequipa)]
      #v(0.35em)
      - *83.3%* still use paper notebooks for sales and *fiados* (credit).
      - *66.7%* fear or suffered fake screenshot fraud (*"yapazo"*).
      - *77.8%* refuse to delegate collections due to balance privacy.
      - *94.4%* reject card POS fees of *3.2%–4.5%*.
      - *88.9%* are unaware of their *Nuevo RUS* monthly cap.
      #v(0.4em)
      #rect(fill: rgb("#1B3B48"), inset: 0.7em, radius: 6pt, width: 100%)[
        #set text(fill: white, size: 10.5pt)
        *Legal Model:* E.I.R.L. + RMT · Segregated EEDE custody (Law 29985, *0% intermediation*).
      ]
    ],
    [
      #image("diagrams/01_viability_chart_en.svg", width: 100%)
    ]
  )
]

// Slide 3: Scope, WBS, RACI (1 A per row) & Deterministic CPM Graph (P2)
#page[
  #slideHeader("02 / SCOPE & SCHEDULE PLANNING (P2)", "Deterministic CPM Graph (blockedBy) & RACI Matrix")
  #align(center, image("diagrams/ieee_cpm_en.svg", height: 42%, fit: "contain"))
  #v(0.2em)
  #grid(
    columns: (0.85fr, 1.35fr),
    gutter: 0.8em,
    rect(fill: rgb("#FAF1DC"), inset: 0.6em, radius: 8pt, width: 100%)[
      #set text(size: 9.5pt)
      *WBS (5 Branches · 18 Packages) & CPM:* \
      *Deterministic CPM* applied over GitHub `blockedBy` (`Slack = 0d` critical; `1–3d` parallel). *BDD:* *Given–When–Then* criteria (`#2–#5`) verified by Maestro + `integration_test`.
    ],
    rect(fill: white, stroke: 0.8pt + rgb("#E7DEC8"), inset: 0.55em, radius: 8pt, width: 100%)[
      #set text(size: 9pt)
      *RACI Matrix (1 single `A` Accountable owner per row):*
      #v(0.15em)
      #table(
        columns: (2.4fr, 0.55fr, 0.5fr, 0.5fr, 0.5fr, 0.5fr),
        inset: 3pt,
        stroke: 0.4pt + rgb("#CBD5E1"),
        table.header([*Package / Area*], [*Alv*], [*Den*], [*Ser*], [*Mat*], [*Fab*]),
        [1.1 PMBOK, EVM & Project \#2], [*A/R*], [C], [C], [C], [C],
        [1.2 BDD, ADR & Domain], [*A/R*], [R], [R], [R], [R],
        [1.3 Ligo BaaS, QR, HMAC, WS], [R], [*A/R*], [R], [I], [R],
        [1.4 Flutter POS, Offline, RBAC], [R], [R], [C], [*A/R*], [R],
        [1.5 RUS, Maestro QA & Closure], [C], [C], [R], [R], [*A/R*],
      )
    ]
  )
]

// Slide 4: COCOMO II vs Bottom-Up, Quality & Risks (P2)
#page[
  #slideHeader("03 / ESTIMATION, QUALITY & RISKS (P2)", "COCOMO II (Upper Bound) vs. Bottom-Up & Risk Matrix")
  #grid(
    columns: (1.15fr, 1fr),
    gutter: 1em,
    [
      #image("diagrams/03_cocomo_vs_bottomup_en.svg", width: 100%)
    ],
    rect(fill: white, stroke: 0.8pt + rgb("#E7DEC8"), inset: 0.9em, radius: 10pt, width: 100%)[
      #set text(size: 10.5pt)
      *Priority Risk Matrix (`Prob × Imp`):*
      #v(0.3em)
      #table(
        columns: (0.55fr, 1.4fr, 0.45fr, 1.6fr),
        inset: 5pt,
        stroke: 0.4pt + rgb("#CBD5E1"),
        table.header([*ID*], [*Risk*], [*Sev*], [*Applied Mitigation*]),
        [R-01], [Slow JS stack], [16], [CR-01: Go 1.26 + Flutter],
        [R-02], ["Yapazo" fraud], [15], [HMAC-SHA256 + idempot.],
        [R-03], [No stall signal], [16], [Offline Queue + `/sync/batch`],
        [R-04], [Balance exposure], [15], [RBAC `403` + asymm. UI],
        [R-05], [Mobile E2E flakiness], [12], [`ValueKey` + Maestro 2.14],
        [R-06], [Nuevo RUS cap], [12], [Guardian alert at `80%`],
      )
    ]
  )
]

// Slide 5: Execution & Control EVM + CR-01 (P3)
#page[
  #slideHeader("04 / EXECUTION & CONTROL (P3)", "Earned Value (EVM) S-Curve & Change Request CR-01")
  #grid(
    columns: (1.15fr, 1fr),
    gutter: 1em,
    [
      #image("diagrams/ieee_evm_en.svg", width: 100%)
    ],
    [
      #set text(size: 10.5pt)
      #table(
        columns: (1.2fr, 0.7fr, 0.7fr, 0.7fr, 0.6fr, 0.6fr),
        inset: 5pt,
        stroke: 0.4pt + rgb("#CBD5E1"),
        table.header([*Milestone*], [*PV*], [*EV*], [*AC*], [*SPI*], [*CPI*]),
        [H1: BDD/ADR], [4,127], [4,127], [3,950], [1.00], [1.04],
        [H2: Domain], [7,566], [7,200], [7,450], [0.95], [0.97],
        [H3: FinTech], [12,037], [11,500], [11,900], [0.96], [0.97],
        [H4: Flutter], [16,508], [15,820], [16,200], [0.96], [0.98],
        [*H5: Closure*], [*18,400*], [*18,400*], [*17,950*], [*1.00*], [*1.03*],
      )
      #v(0.4em)
      #rect(fill: rgb("#FEF3C7"), inset: 0.8em, radius: 8pt, width: 100%)[
        #set text(size: 10pt)
        *AC Note:* Valued effort (`real hours × S/ 35/h + sandbox`), non-cash. \
        *CR-01 (Nov 24):* Go 1.26 + Flutter + Maestro (`+4d`, `-S/ 450`). \
        *AC-01:* Sync `20/20` issues + `blockedBy` · *AC-02:* Fix `7.1px` overflow.
      ]
    ]
  )
]

// Slide 6: Dedicated Slide — GitHub Project #2 Evidence (P3)
#page(fill: rgb("#0F1E24"))[
  #text(size: 10pt, weight: "bold", fill: rgb("#F59E0B"))[04B / MANAGEMENT EVIDENCE IN GITHUB PROJECT \#2]
  #v(0.1em)
  #text(size: 18.5pt, weight: "bold", fill: white)[Full Board: Table View, Kanban (20/20 Done) & Roadmap Gantt]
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

// Slide 7: Hexagonal Architecture (P5)
#page[
  #slideHeader("05 / HEXAGONAL ARCHITECTURE (P5)", "Domain Isolation, Ports, Adapters & Anti-Fraud Loop")
  #image("diagrams/ieee_hexagonal_en.svg", width: 100%)
]

// Slide 8: Dedicated Slide — Real Android App Screenshots (P5)
#page(fill: rgb("#0F1E24"))[
  #text(size: 10pt, weight: "bold", fill: rgb("#10B981"))[05B / REAL ANDROID PRODUCT EVIDENCE (PIXEL8 & 2409BRN2CL)]
  #v(0.1em)
  #text(size: 20pt, weight: "bold", fill: white)[E2E Flow: Clerk RBAC → Dynamic QR → Green WebSocket → Owner RUS 80%]
  #v(0.4em)
  #grid(
    columns: (1fr, 1fr, 1fr, 1fr),
    gutter: 0.8em,
    [
      #image("../e2e/screenshots/01_clerk_rbac_pos.png", width: 100%, height: 74%, fit: "contain")
      #align(center, text(size: 10pt, fill: rgb("#CBD5E1"))[1. Clerk RBAC (4 tabs)])
    ],
    [
      #image("../e2e/screenshots/02_dynamic_qr.png", width: 100%, height: 74%, fit: "contain")
      #align(center, text(size: 10pt, fill: rgb("#CBD5E1"))[2. Dynamic QR + Sandbox])
    ],
    [
      #image("../e2e/screenshots/03_green_confirmation.png", width: 100%, height: 74%, fit: "contain")
      #align(center, text(size: 10pt, fill: rgb("#10B981"))[3. WS HMAC Confirmation])
    ],
    [
      #image("../e2e/screenshots/04_owner_rus_alert.png", width: 100%, height: 74%, fit: "contain")
      #align(center, text(size: 10pt, fill: rgb("#F59E0B"))[4. Owner EEDE & RUS 80.8%])
    ]
  )
]

// Slide 9: Traceability, Verification & Closure (P5)
#page[
  #slideHeader("06 / TRACEABILITY, VERIFICATION & CLOSURE (P5)", ">= 90% Functional Completion & Reproducible Tests")
  #grid(
    columns: (1.2fr, 1fr),
    gutter: 1em,
    rect(fill: white, stroke: 0.8pt + rgb("#E7DEC8"), inset: 0.8em, radius: 10pt, width: 100%)[
      #set text(size: 10.5pt)
      *Traceability (BDD → Code → Test):*
      #v(0.25em)
      #table(
        columns: (1.3fr, 0.7fr, 1.4fr),
        inset: 4.5pt,
        stroke: 0.4pt + rgb("#CBD5E1"),
        table.header([*Capability*], [*Issues*], [*Verification*]),
        [KYC Onboarding + RBAC], [`#2, #19`], [`TestFullAPIRBAC`, Maestro `01`],
        [Numpad + QR + HMAC + WS], [`#3,#12,#13,#18`], [`TestWebhookHMAC`, Maestro `02`],
        [Stock + Fiados + Credit], [`#4,#5,#9,#10`], [`TestProductStock`, Maestro `03`],
        [Offline Sync + Blind Shift], [`#8,#15,#16`], [`TestBlindShift`, Maestro `04`],
        [RUS Guardian + PayOut], [`#20`], [`TestNuevoRUS`, Maestro `05`],
      )
    ],
    rect(fill: rgb("#1B3B48"), inset: 1em, radius: 10pt, width: 100%)[
      #set text(fill: white, size: 12pt)
      *Closure Results (`5/5` Milestones):*
      #v(0.4em)
      - *Go 1.26:* `6/6` `-race` suites in *1.15 s* (`0` `arch_test` violations).
      - *Flutter 3.50:* `0` lints, `4/4` unit/widget tests, `integration_test` (`30 s`).
      - *Maestro 2.14 Android:* *`5/5` flows PASS* on `Pixel8` (`2m 34s`).
      - *CI/CD:* GitHub Actions green.
      - *Live Demo:* *"Reset Demo Data"* button + idempotent USB-C `scrcpy`.
    ]
  )
]

// Slide 10: Team Contribution (P6-P8)
#page[
  #slideHeader("07 / INDIVIDUAL CONTRIBUTION (P6–P8)", "Traceable Ownership, Indicators & Defense")
  #set text(size: 11pt)
  #table(
    columns: (1.5fr, 1.1fr, 2.5fr),
    inset: 7pt,
    stroke: 0.5pt + rgb("#CBD5E1"),
    table.header([*Member*], [*Issues / WBS*], [*Management, Implementation & Verifiable Indicator*]),
    [Mathias Barrios (`@mbarrios28`)], [`#5, #10, #14, #17`], [18-vendor validation, viability (`NPV +S/16,420`), Numpad POS, Fiados & 5 Maestro E2E flows.],
    [Fabiana Pacheco (`@FabbPP`)], [`#6, #11, #15, #21`], [Scope/WBS, Hexagonal ADR, Ligo BaaS client, SQLite/LocalStore & Closure Report.],
    [Sergio Hancco (`@shanccom`)], [`#4, #9, #13, #20`], [COCOMO II vs. 495h (`BAC S/18,400`), QA metrics, WebSocket Hub `<100ms`, Stock & RUS 80%.],
    [Denise Huacani (`@DeniseHuacani`)], [`#3, #8, #12, #19`], [Risks (`R-01..R-06`), Traceability, HMAC-SHA256, `OWNER/CLERK` RBAC (`100% 401/403`) & Blind Shift.],
    [Alvaro Quispe (`@alvaro9rqc`)], [`#2, #7, #16, #18`], [Project \#2 (`blockedBy` CPM), EVM (`SPI 1.00`, `CPI 1.03`), `CR-01`, Go Domain, QR, Sync & Live Demo.],
  )
]
