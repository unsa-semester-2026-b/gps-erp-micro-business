#import "@preview/charged-ieee:0.1.4": ieee

#show: ieee.with(
  title: [Hybrid PMBOK-Scrumban Project Management and Anti-Fraud Hexagonal Architecture for a Mobile Micro-ERP with Embedded BaaS],
  abstract: [
    Microenterprises constitute over 95% of Peru's productive economy, yet traditional retail stalls (1–4 workers) remain underserved by desktop-oriented Enterprise Resource Planning (ERP) platforms and vulnerable to static-QR payment fraud (*"yapazo"*), percentage-fee erosion (2.95%–4.5% of gross revenue), and owner balance exposure when delegating sales. This paper presents both the software engineering project management methodology and the resulting software architecture of an *Offline-First* Mobile Micro-ERP integrated with Banking-as-a-Service (BaaS) segregated electronic-money accounts (EEDE, Peruvian Law No. 29985). Structured field validation with 18 micro-merchants in Arequipa, Peru informed a financially viable flat-rate SaaS model (S/ 20.00/month, breaking even at 189 stalls with a 12-month NPV of +S/ 16,420.00 and an IRR of 48.6%). To deliver #sym.gt.eq 90% verified functionality within a 4.5-week window, the team applied a hybrid PMBOK + Scrumban framework tracked in GitHub Projects using deterministic Critical Path Method (CPM) over native issue dependencies, Behavior-Driven Development (BDD) acceptance criteria, and COCOMO II upper-bound effort calibration against agile bottom-up estimation (495 real hours; BAC = S/ 18,400.00). Through controlled change request `CR-01` migrating to a Go 1.26 hexagonal backend and Flutter 3.50 client, the project closed all 20 issues on schedule (`SPI = 1.00`) and under valued effort budget (`CPI = 1.03`), achieving zero architectural boundary violations, 1.15 s Go `-race` verification, and 5/5 automated Android end-to-end (E2E) flows in Maestro 2.14.
  ],
  authors: (
    (
      name: "Alvaro Raul Quispe Condori",
      department: [School of Systems Engineering],
      organization: [Universidad Nacional de San Agustín],
      location: [Arequipa, Peru],
      email: "aquispecondo@unsa.edu.pe",
    ),
    (
      name: "Fabiana Francinet Pacheco Palo",
      department: [School of Systems Engineering],
      organization: [Universidad Nacional de San Agustín],
      location: [Arequipa, Peru],
      email: [GitHub: \@FabbPP],
    ),
    (
      name: "Denise Andrea Huacani Jara",
      department: [School of Systems Engineering],
      organization: [Universidad Nacional de San Agustín],
      location: [Arequipa, Peru],
      email: "dhuacanij@unsa.edu.pe",
    ),
    (
      name: "Sergio Danilo Hancco Mullisaca",
      department: [School of Systems Engineering],
      organization: [Universidad Nacional de San Agustín],
      location: [Arequipa, Peru],
      email: "shanccom@unsa.edu.pe",
    ),
    (
      name: "Mathias Alonso Barrios Medina",
      department: [School of Systems Engineering],
      organization: [Universidad Nacional de San Agustín],
      location: [Arequipa, Peru],
      email: "mbarriosmed@unsa.edu.pe",
    ),
  ),
  index-terms: (
    "Micro-ERP",
    "Hybrid Project Management",
    "Critical Path Method",
    "Earned Value Management",
    "Hexagonal Architecture",
    "FinTech BaaS",
    "End-to-End Mobile Testing",
  ),
  bibliography: bibliography("../informe/references.bib"),
  figure-supplement: [Fig.],
)

#set text(font: ("Nimbus Roman", "Liberation Serif"), size: 10pt)
#show raw: set text(font: "Liberation Mono", size: 8pt)

= Introduction and Problem Statement

According to the National Institute of Statistics and Informatics (INEI), more than 95% of Peru's formal and semi-formal business fabric consists of microenterprises @inei2023mype, with a large share operating under simplified tax brackets such as the *Nuevo Régimen Único Simplificado* (Nuevo RUS) and employing one to four workers per retail stall. In traditional supply markets, fairs, and neighborhood stores, daily inventory tracking, cash control, and customer credit (*"fiados"*) still rely predominantly on paper notebooks.

While interoperable digital wallets promoted by the Central Reserve Bank of Peru (BCRP) @bcrp2023interop accelerated QR-based payments, static printed QR codes introduced severe operational vulnerabilities. Conventional Enterprise Resource Planning (ERP) suites fail to close this gap because they assume desktop workstations, formal double-entry accounting, dedicated administrative staff, and multi-minute checkout workflows.

To ground the problem empirically, we conducted structured field interviews with 18 micro-merchants in traditional markets in Arequipa, Peru (Andrés Avelino Cáceres Commercial Platform and San Camilo Market). Five quantitative findings emerged:
- *Paper-bound operations:* 83.3% record daily sales and customer credit manually in physical notebooks.
- *Payment screenshot fraud:* 66.7% report losses from or fear of tampered transfer screenshots (*"el yapazo"*).
- *Delegation paralysis:* 77.8% refuse to delegate digital collections to clerks because commercial wallet confirmations expose the owner's bank balance.
- *Commission rejection:* 94.4% reject traditional POS card fees (3.2%–4.5% + VAT) given grocery gross margins of only 8%–15%.
- *Tax-threshold blindness:* 88.9% are unaware of their proximity to monthly Nuevo RUS billing caps (S/ 5,000 Category 1; S/ 8,000 Category 2).

This paper makes two integrated contributions: (1) an auditable *hybrid PMBOK–Scrumban project management methodology* pairing deterministic Critical Path Method (CPM) scheduling, COCOMO II upper-bound calibration, Earned Value Management (EVM), and quantitative quality gates; and (2) an *event-driven, Offline-First Hexagonal Micro-ERP* integrating cryptographic HMAC-SHA256 webhooks, asymmetric RBAC, and segregated electronic-money custody under Peruvian Law No. 29985 @sbs2013ley29985.

= Related Work and Comparative Gaps

Existing commercial and academic solutions fall into five categories, summarized comparatively in @tab:comparative.

== Enterprise and SME ERP Systems (Tiers 1–3)
Tier-1 suites such as SAP S/4HANA and Oracle Cloud ERP deliver deep financial consolidation under IFRS @davenport1998, yet require multi-month consulting deployments and server investments unsuitable for micro-merchants @aloini2012. Tier-2/3 SaaS platforms such as Odoo and Alegra reduce licensing barriers for 10–50 employee firms @haddara2012, but remain desktop-browser centric: issuing an electronic invoice or journal entry interrupts rapid 5–10 second counter service.

== POS Aggregators and P2M Wallets
Dedicated POS terminals (Niubiz, Izipay, Culqi) prevent fake payment proofs @moran2020mobilepos, yet charge 3.2%–4.5% per transaction—eroding over a third of net profit on low-margin staples—while offering no inventory, clerk RBAC, or RUS tax monitoring. Conversely, person-to-merchant wallets (Yape Empresa, Plin) printed on static stickers force clerks to inspect customer screens, creating both *"yapazo"* fraud exposure and patrimonial privacy conflicts.

== Mobile Digital Ledgers and Regulatory Gaps
International mobile ledgers such as Treinta, Kyte, Loyverse, and Khatabook establish smartphones as micro-retail hubs @gupta2021microerp, yet lack native BCRP QR interoperability and Peruvian Nuevo RUS rules. Furthermore, informal SaaS payment wrappers that pool merchant funds into a single software-provider bank account risk unauthorized financial intermediation under SBS oversight @sbs2013ley29985 and cross-tax liabilities before SUNAT.

#figure(
  placement: top,
  scope: "parent",
  caption: [Multidimensional Comparison of Enterprise Management and Payment Paradigms],
  table(
    columns: (1.1fr, 1.1fr, 1.05fr, 1.1fr, 1.25fr),
    align: left,
    inset: 4pt,
    stroke: (x, y) => if y == 0 or y == 1 { (top: 0.6pt, bottom: 0.4pt) } else { (bottom: 0.3pt + luma(210)) },
    table.header[*Dimension*][*Tier-1 ERP (SAP/Oracle)*][*SME ERP (Odoo/Alegra)*][*POS / Wallets (Izipay/Yape)*][*Proposed Micro-ERP*],
    [*Access Device*], [Servers & desktop clients], [Laptop / web browser], [Proprietary POS or owner phone], [Standard Android / iOS phone],
    [*Checkout Latency*], [2–5 min / entry], [30–60 s / invoice], [5–15 s / payment], [*3–7 s / tactile cycle*],
    [*Pricing Model*], [High licenses & consulting], [\$30–\$150 USD/month], [2.95%–4.5% take-rate / sale], [*Flat S/ 20.00/month SaaS*],
    [*Employee RBAC*], [Complex corporate matrix], [Module permissions], [None or shared owner phone], [*Asymmetric Clerk/Owner RBAC*],
    [*Payment Proof*], [Deferred bank sync], [Manual statement upload], [Visual customer screen check], [*HMAC Webhook + WS push*],
    [*Fund Custody*], [Corporate bank accounts], [Business bank accounts], [Gateway settlement balance], [*Segregated EEDE CCI (Law 29985)*],
    [*Tax Monitoring*], [Full statutory ledgers], [Standard e-invoicing], [None (audit exposure)], [*Automated 80% Nuevo RUS alert*],
  ),
) <tab:comparative>

= Project Management Approach and Method

To deliver a reproducible software product exceeding 90% functional completeness within 4.5 weeks (November 13 to December 14, 2026), we adopted a hybrid management framework aligned with the *PMBOK Guide (7th Ed.)* @pmi2021pmbok combined with iterative Scrumban execution over five milestones (`H1`–`H5`) and 20 tracked work items (`#2`–`#21`) in GitHub Projects.

== Scope Baseline, 4-Level WBS, and RACI Governance
The Scope Statement established 11 verifiable v1.0 deliverables (KYC onboarding with segregated CCI, asymmetric `OWNER`/`CLERK` RBAC, tactile Numpad POS, dynamic QR + HMAC-SHA256 webhooks, WebSocket alerts, Offline-First queue sync, stock alerts, customer credit *fiados*, blind shift close, 80% Nuevo RUS Guardian, and Android E2E QA) while explicitly excluding live production banking credentials and direct SUNAT OSE electronic-receipt transmission.

The Work Breakdown Structure (WBS) decomposes all work into four hierarchical levels across five Level-2 branches and 18 work packages: `1.1` PMBOK/EVM Governance, `1.2` BDD Specs & Hexagonal Domain, `1.3` Ligo BaaS & Anti-Fraud Security, `1.4` Flutter POS & Offline Engine, and `1.5` Nuevo RUS Guardian, Maestro E2E QA, and Closure. Responsibility assignment enforces a strict *RACI single-accountability rule*: every row in @tab:raci assigns exactly one Accountable (`A`) owner alongside Responsible (`R`), Consulted (`C`), and Informed (`I`) roles.

#figure(
  caption: [RACI Responsibility Matrix (Exactly One Accountable Owner per Row)],
  table(
    columns: (1.8fr, auto, auto, auto, auto, auto),
    align: (left, center, center, center, center, center),
    inset: 3.5pt,
    stroke: (x, y) => if y <= 1 { (top: 0.6pt, bottom: 0.4pt) } else { (bottom: 0.3pt + luma(210)) },
    table.header[*WBS Branch*][*Alv*][*Den*][*Ser*][*Mat*][*Fab*],
    [1.1 PMBOK, EVM, Project \#2], [*A/R*], [C], [C], [C], [C],
    [1.2 BDD, ADR, Domain], [*A/R*], [R], [R], [R], [R],
    [1.3 BaaS, QR, HMAC, WS], [R], [*A/R*], [R], [I], [R],
    [1.4 Flutter POS, Offline, RBAC], [R], [R], [C], [*A/R*], [R],
    [1.5 RUS, Maestro QA, Closure], [C], [C], [R], [R], [*A/R*],
  ),
) <tab:raci>

== Deterministic CPM Scheduling and BDD Verification
Scheduling employed *deterministic Critical Path Method (CPM)* computed directly over GitHub's native `blockedBy` / `blocking` dependency graph and Roadmap/Gantt timeline (@fig:cpm)—without three-point probabilistic PERT (`O/M/P`) estimates. The zero-slack Critical Path chains `#2–#5` (BDD) #sym.arrow `#6` (ADR-01) #sym.arrow `#7` (Domain) #sym.arrow `#11` (Ligo BaaS) #sym.arrow `#18` (Dynamic QR) #sym.arrow `#12` (HMAC Webhook) #sym.arrow `#13` (WebSocket Hub) #sym.arrow `#17` (Maestro QA) #sym.arrow `#21` (Closure), while core shift/stock/credit (`#8–#10`), RBAC/RUS (`#14, #19, #20`), and offline synchronization (`#15–#16`) executed in parallel branches with 1–3 days of float. Requirements `#2–#5` were authored as Behavior-Driven Development (BDD) *Given–When–Then* specifications and verified directly by five Maestro Android flows and Flutter `integration_test`.

#figure(
  placement: top,
  scope: "parent",
  image("diagrams/ieee_cpm_en.svg", width: 88%),
  caption: [Deterministic Critical Path graph across native GitHub `blockedBy` dependencies (critical chain in red, parallel branches in slate).],
) <fig:cpm>

== Effort Calibration: COCOMO II vs. Agile Bottom-Up
Functional scope was sized at 107 Story Points across 20 issues, totaling approximately 4.2 KSLOC when counting generated scaffolding (`flutter create`, Android/Linux runner config, and Maestro YAML) and ~2.1 KSLOC of bespoke domain/UI logic. Applying COCOMO II Post-Architecture,
$ "PM" = 2.94 times (4.2)^(1.10) times 0.92 approx 13.1 "PM" , $ <eq:cocomo>
yielded an upper parametric ceiling (13.1 person-months, ~2,000 h). Contrasting this ceiling against our agile Story Point breakdown and cross-layer reuse enabled by Hexagonal Architecture fixed realistic bottom-up effort at *495 real hours* (99 h/member across five developers). Valuing engineering effort at an academic reference rate of S/ 35.00/h (S/ 17,325.00) plus S/ 275.00 sandbox/cloud infrastructure and an S/ 800.00 contingency reserve established a Budget at Completion of *`BAC = S/ 18,400.00`*.

= Technical Architecture and Viability Model

== Clean Hexagonal Architecture and Offline-First Client
To isolate business invariants from transport and persistence volatility, the backend was engineered in *Go 1.26* under Clean/Hexagonal Architecture @martin2017clean (@fig:hexagonal), compiled with `modernc.org/sqlite` (zero CGO runtime overhead). All dependencies point strictly inward: infrastructure adapters (`httpapi`, `ws`, `ligo`, `sqlite`, `auth`) depend on application use cases and domain ports, never vice versa. Architectural compliance is enforced on every commit by `arch_test.go` via `go/parser` AST import scanning (`0` allowed violations).

#figure(
  placement: top,
  scope: "parent",
  image("diagrams/ieee_hexagonal_en.svg", width: 86%),
  caption: [Hexagonal Architecture (Ports and Adapters) verified automatically by `TestHexagonalArchitectureBoundaries` in Go.],
) <fig:hexagonal>

On mobile, *Flutter 3.50* (Dart 3.14) implements an MVVM + Repository structure backed by a `LocalStorageService` outbox queue. When stalls lose cellular signal (`R-03`), cash and credit sales persist locally with deterministic UUID v4 `idempotency_key` identifiers and flush automatically to `/api/v1/sync/batch` upon reconnection without duplicate ledger entries.

== Anti-Fraud Loop, Asymmetric RBAC, and Nuevo RUS Guardian
1. *Cryptographic Anti-Yapazo Loop:* Each checkout invokes the `LigoBaaSClient` port to mint a unique BCRP-interoperable dynamic QR string bound to the merchant's segregated EEDE CCI account (zero fund custody by the SaaS provider @sbs2013ley29985). Transfer confirmation arrives solely via signed HTTP `POST` webhooks verified in constant time (`hmac.Equal` over `HMAC-SHA256`), immediately triggering a WebSocket push (`< 100 ms` local latency) that displays a full-screen green confirmation on the clerk's device. Forged payloads return `HTTP 401` and log a red security alert.
2. *Asymmetric RBAC and Blind Shift Close:* JWT middleware separates `OWNER` and `CLERK` roles. Clerks see four POS tabs (Charge, Stock, Fiados, Shift) and perform *Blind Shift Closing*, entering physical cash counts without seeing expected system totals; owner balance endpoints and `PayOut 24/7` withdrawals enforce `HTTP 403 Forbidden` for clerks.
3. *Nuevo RUS Tax Guardian:* A background domain evaluator accumulates monthly gross sales per calendar month and dispatches proactive `80%` threshold warnings (`S/ 4,000` in Cat. 1; `S/ 6,400` in Cat. 2) to the owner dashboard before forced tax recategorization occurs.

== Financial Viability Model
Assuming a Peruvian *E.I.R.L.* under the *Régimen MYPE Tributario* (RMT) charging a flat *S/ 20.00/month* subscription (net price S/ 16.95 + VAT; S/ 15.00 unit contribution margin against S/ 2,830.00/month fixed operating costs), break-even occurs at *189 active stalls*. For a representative stall selling S/ 500/day (S/ 15,000/month), monthly fee burden drops from S/ 585.00 (3.90% traditional POS) or S/ 442.50 (2.95% commercial wallet) to *S/ 20.00* (95%–96.6% cost reduction). Over a 12-month SaaS ramp (60 to 650 stalls, S/ 12,000 initial capital, 15% discount rate), discounted cash-flow projection yields *`NPV = +S/ 16,420.00`*, *`IRR = 48.6%`*, and payback in month 8.

= Quantitative Indicators, Control, and Results

== Earned Value Management (EVM) and Change Request `CR-01`
Progress was monitored at each milestone using EVM against `BAC = S/ 18,400.00` (@tab:evm and @fig:evm). Importantly, Actual Cost (`AC`) represents *valued engineering effort* (logged hours multiplied by the S/ 35.00/h academic rate plus sandbox costs), rather than real cash disbursement.

#figure(
  caption: [Earned Value Management (EVM) Tracking Across Milestones],
  table(
    columns: (1.25fr, auto, auto, auto, auto, auto),
    align: (left, right, right, right, right, right),
    inset: 3.5pt,
    stroke: (x, y) => if y <= 1 { (top: 0.6pt, bottom: 0.4pt) } else { (bottom: 0.3pt + luma(210)) },
    table.header[*Milestone*][*PV*][*EV*][*AC*][*SPI*][*CPI*],
    [H1: BDD/ADR (18/11)], [4,127], [4,127], [3,950], [1.00], [1.04],
    [H2: Domain (24/11)], [7,566], [7,200], [7,450], [0.95], [0.97],
    [H3: FinTech (30/11)], [12,037], [11,500], [11,900], [0.96], [0.97],
    [H4: Flutter (06/12)], [16,508], [15,820], [16,200], [0.96], [0.98],
    [*H5: Closure (14/12)*], [*18,400*], [*18,400*], [*17,950*], [*1.00*], [*1.03*],
  ),
) <tab:evm>

At Milestone 2 (November 24), slow JS runtime setup and integration friction (`R-01`) lowered schedule performance to `SPI = 0.95`. The change control board approved *`CR-01`*: adopting Go 1.26 (`< 1.2 s` build/test turnaround) with embedded SQLite, Flutter 3.50, and Maestro 2.14 mobile UI automation, extending final closure by 4 days (December 10 to 14) while achieving S/ 450.00 in net valued-effort savings (`AC = S/ 17,950.00`, final `SPI = 1.00`, `CPI = 1.03`). Two corrective actions resolved operational gaps during execution: *`AC-01`* synchronized all 20 issues (`#2–#21`) and native `blockedBy` links via `sync_github_project.py`, and *`AC-02`* fixed a `7.1 px` horizontal RenderFlex overflow in the Nuevo RUS category dropdown discovered on a physical Android phone (`2409BRN2CL`), locked in with a `340 px` viewport widget regression test.

#figure(
  image("diagrams/ieee_evm_en.svg", width: 100%),
  caption: [EVM S-Curve (`PV`, `EV`, `AC`) highlighting `CR-01` recovery to `SPI = 1.00` and `CPI = 1.03` at closure.],
) <fig:evm>

== Quality Gates, Risk Mitigation, and E2E Verification
All predefined quantitative quality criteria passed on the final codebase (@tab:quality). Full bidirectional traceability from functional requirements (`RF-01`–`RF-09`, `RNF-01`) to WBS packages, GitHub issues, and automated tests was verified without unverified gaps.

#figure(
  caption: [Quantitative Quality Gates and Final Verification Results],
  table(
    columns: (1.15fr, 1.15fr, 1.2fr),
    align: left,
    inset: 3.5pt,
    stroke: (x, y) => if y <= 1 { (top: 0.6pt, bottom: 0.4pt) } else { (bottom: 0.3pt + luma(210)) },
    table.header[*Quality Metric*][*Target Gate*][*Measured Result*],
    [Hexagonal Isolation], [0 violations (`arch_test`)], [`0` violations (`PASS`)],
    [Backend Speed (`-race`)], [`< 3 s` vet + test suite], [`1.15 s` (`6/6` Go suites)],
    [Anti-Fraud & RBAC], [`100%` reject (`401`/`403`)], [`100%` verified API + E2E],
    [Mobile UI Hygiene], [`0` lints, `0` overflows], [`0` issues (`340 px` tested)],
    [E2E Coverage], [#sym.gt.eq 90% core workflows], [`5/5` Maestro Android (`2m 34s`)],
  ),
) <tab:quality>

Executed on a real Android emulator (`Pixel8`) via Maestro 2.14 and validated interactively over USB-C (`scrcpy`) on a physical Xiaomi device (`2409BRN2CL`) equipped with an idempotent demo-reset control, the five E2E suites verified clerk RBAC isolation, dynamic QR anti-*yapazo* rejection (`401`) and green WebSocket settlement (`S/ 160.00`), inventory/credit updates, offline sale queuing with `/sync/batch` reconciliation and blind shift closing, and automatic 80.8% Nuevo RUS alerting prior to owner PayOut (@fig:android_e2e).

#figure(
  placement: top,
  scope: "parent",
  box(width: 82%, grid(
    columns: (1fr, 1fr, 1fr, 1fr),
    gutter: 6pt,
    image("../e2e/screenshots/01_clerk_rbac_pos.png", width: 100%),
    image("../e2e/screenshots/02_dynamic_qr.png", width: 100%),
    image("../e2e/screenshots/03_green_confirmation.png", width: 100%),
    image("../e2e/screenshots/04_owner_rus_alert.png", width: 100%),
  )),
  caption: [Real Android E2E execution sequence captured during Maestro 2.14 verification: (1) Clerk RBAC 4-tab POS, (2) Dynamic QR & sandbox fraud simulator, (3) WebSocket HMAC green confirmation, and (4) Owner segregated EEDE balance with 80.8% Nuevo RUS alert.],
) <fig:android_e2e>

= Discussion

The empirical outcomes (`SPI = 1.00`, `CPI = 1.03`, zero architectural violations, and 100% automated pass rates across Go unit/race tests, Flutter `integration_test`, and Maestro E2E flows) indicate that pairing structured PMBOK baselines with dependency-driven GitHub tracking and a fast-compiling typed stack meaningfully reduces late integration rework. Particularly decisive was `CR-01`: switching to Go 1.26 compressed backend compile-and-race feedback to `1.15 s`, allowing developers to iterate rapidly on HMAC webhook validation, concurrency-safe offline sync, and automated E2E flows without exhausting the 4.5-week academic schedule.

Similarly, contrasting the COCOMO II parametric upper bound (`13.1 PM`) against agile bottom-up planning (`495 h`) demonstrates why raw SLOC models overestimate modern cross-platform scaffolds unless boilerplate code (`flutter create`, platform runners, YAML flows) is factored out from domain complexity and hexagonal reuse.

*Limitations and Threats to Validity:* Three boundaries constrain generalization of the present prototype. First, Ligo Connect BaaS settlement and HMAC triggers currently execute against an embedded cryptographic sandbox rather than live SBS-licensed production keys; however, isolating external calls behind `LigoBaaSClient` and `WebhookVerifier` ports lets production credentials swap in without modifying domain entities. Second, direct SUNAT OSE electronic receipt emission was excluded from v1.0 scope. Third, financial EVM `AC` reflects valued academic effort rather than real commercial payroll, and field interviews (`n = 18`) were localized to Arequipa markets.

= Conclusion

Conventional desktop ERPs, percentage-fee POS gateways, and static-QR wallets fail to reconcile rapid counter checkout, clerk fraud prevention, patrimonial privacy, and regulatory safety for micro-merchants. By combining a hybrid PMBOK–Scrumban management discipline (deterministic CPM, calibrated COCOMO II, single-accountable RACI, and EVM with `CR-01`) with a Go 1.26 + Flutter 3.50 Hexagonal Offline-First architecture, this work delivered a reproducible, verified Mobile Micro-ERP meeting all scope, quality, and budget objectives (`SPI = 1.00`, `CPI = 1.03`, `5/5` Android E2E flows). Future work will focus on connecting production EEDE BaaS credentials, integrating SUNAT OSE simplified receipts for RMT graduates, and conducting longitudinal usability trials across larger merchant cohorts.
