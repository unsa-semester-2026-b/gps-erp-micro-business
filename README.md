# Micro-ERP Móvil + FinTech para Microcomerciantes (GPS - EPIS UNSA)

> **Asignatura:** Gestión de Proyectos de Software (Semestre 2026-B)  
> **Institución:** Escuela Profesional de Ingeniería de Sistemas — Universidad Nacional de San Agustín (UNSA)  
> **Tablero, Roadmap y Dependencias (GitHub Project #2):** [GPS - ERP Móvil para Microcomerciantes](https://github.com/orgs/unsa-semester-2026-b/projects/2)

---

## 1. Descripción del Proyecto

Solución **Micro-ERP Móvil *Offline-First*** enfocada en puestos de mercados de abasto, ferias y bodegas de barrio en el Perú (1 a 4 trabajadores, régimen Nuevo RUS).

Integra **cobranza inmediata interoperable con QR dinámico (Yape / Plin / BCRP)** validada criptográficamente por **Webhooks HMAC-SHA256** y difundida en milisegundos mediante **WebSockets**, erradicando el fraude por comprobante falso (*"el yapazo"*), aislando el patrimonio del titular mediante **cuentas de dinero electrónico segregadas EEDE (Ligo Connect — Ley N° 29985)** y protegiendo la continuidad del negocio con **RBAC Asimétrico**, **Arqueo Ciego**, **Inventario**, **Fiados** y **Guardián Nuevo RUS (alerta 80%)**.

---

## 2. Equipo de Trabajo

| Integrante | Usuario GitHub | Rol y Módulos |
| :--- | :--- | :--- |
| **Alvaro Raul Quispe Condori** | [@alvaro9rqc](https://github.com/alvaro9rqc) | Coordinador Técnico · Dominio Puro, QR Dinámico, Sync Offline, CI/CD & EVM |
| **Fabiana Francinet Pacheco Palo** | [@FabbPP](https://github.com/FabbPP) | Arquitectura Hexagonal, Cliente BaaS Ligo, Persistencia SQLite/LocalStore & Cierre |
| **Denise Andrea Huacani Jara** | [@DeniseHuacani](https://github.com/DeniseHuacani) | Seguridad Webhooks HMAC-SHA256, RBAC Asimétrico, Arqueo Ciego & Trazabilidad |
| **Sergio Danilo Hancco Mullisaca** | [@shanccom](https://github.com/shanccom) | Hub WebSocket Tiempo Real, Inventario/Alertas Stock & Guardián Nuevo RUS |
| **Mathias Alonso Barrios Medina** | [@mbarrios28](https://github.com/mbarrios28) | Interfaz Numpad POS Flutter, Fiados/Créditos, QA `integration_test` & Maestro E2E |

---

## 3. Stack Tecnológico

- **Backend (`backend/`):** **Go 1.26** bajo Arquitectura Limpia / Hexagonal (`domain` → `application` → `infrastructure`), SQLite embebido puro (`modernc.org/sqlite`), WebSockets (`gorilla/websocket`), firma HMAC-SHA256 y verificación automática de fronteras (`arch_test.go`).
- **Cliente Móvil (`mobile_app/`):** **Flutter 3.50** (Dart 3.14) con patrón MVVM + Repositorios, cola transaccional *Offline-First*, QR dinámico (`qr_flutter`) y accesibilidad/identificadores completos (`ValueKey` + `Semantics`).
- **Pruebas E2E Móviles (`mobile_app/integration_test/` y `e2e/maestro/`):** **Flutter `integration_test`** nativo + **Maestro 2.14** ejecutado sobre emulador Android (`Pixel8`).
- **Documentación & Gestión (`docs/` y `informe/`):** Paquete PMBOK/Ágil completo (`P1`–`P8`) + Artículo y Presentación compilados en **Typst 0.15.1**.

---

## 4. Estructura del Repositorio

```text
.
├── backend/                     # Servidor Go 1.26 (Clean / Hexagonal Architecture)
│   ├── cmd/server/main.go       # Entrypoint HTTP + WebSocket (:8080)
│   ├── internal/
│   │   ├── domain/              # Entidades puras, invariantes y puertos
│   │   ├── application/         # Casos de uso (POS, Webhook, Caja, Stock, Fiados, RUS, Sync)
│   │   ├── infrastructure/      # Adaptadores SQLite, Ligo Sandbox/HMAC, WS Hub, Auth JWT/RBAC, HTTP
│   │   └── app/container.go     # Inyección de dependencias y seed demo
│   └── tests/                   # arch_test.go, domain_test.go, webhook_hmac_test.go, api_integration_test.go
├── mobile_app/                  # Aplicación Móvil Flutter 3.50
│   ├── lib/                     # Core, Domain, Data Services, ViewModels, Views RBAC
│   ├── test/widget_test.dart    # Pruebas unitarias y de widgets (RBAC, QR, Offline)
│   └── integration_test/        # Flutter integration_test nativo
├── e2e/maestro/                 # 5 flujos YAML E2E en Android + capturas en e2e/screenshots/
├── docs/
│   ├── gestion/                 # Evidencias PMBOK/Ágil (P1–P8): Acta, EDT, RACI, EVM, CR-01, Cierre
│   ├── articulo_final.pdf       # Artículo académico + gestión compilado con Typst
│   └── presentacion_final.pdf   # Diapositivas de sustentación final
├── informe/                     # Fuentes Typst del artículo
├── scripts/sync_github_project.py
└── Makefile
```

---

## 5. Ejecución y Verificación Rápida

```bash
# 1. Verificar Backend Go (vet, arquitectura hexagonal, -race y compilación < 2s)
make backend-test
make backend-build

# 2. Levantar servidor local con datos demo (titular/1234, cajero1/1234, PIN 4321)
./backend/bin/microerp-server -addr :8080 -db /tmp/microerp_dev.db -seed

# 3. Verificar Flutter (analyze + unit/widget tests)
make flutter-test

# 4. Ejecutar pruebas E2E táctiles con Maestro en emulador Android
adb reverse tcp:8080 tcp:8080
maestro test e2e/maestro/
```
