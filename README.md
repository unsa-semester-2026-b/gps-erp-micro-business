# ERP Móvil para Microcomerciantes con FinTech Integrada (GPS - EPIS UNSA)

> **Asignatura:** Gestión de Proyectos de Software (Semestre 2026-B)  
> **Institución:** Escuela Profesional de Ingeniería de Sistemas — Universidad Nacional de San Agustín (UNSA)  
> **Tablero y Cronograma (GitHub Projects / Gantt):** [Proyecto #2: GPS - ERP Móvil para Microcomerciantes](https://github.com/orgs/unsa-semester-2026-b/projects/2)

---

## 1. Descripción del Proyecto

Solución SaaS ligera (Micro-ERP / Mobile-First) diseñada específicamente para puestos de mercados de abasto, ferias y microcomercio minorista en el Perú (hasta 4 empleados). 

El sistema resuelve la brecha de escala de los ERPs corporativos tradicionales integrando la cobranza inmediata con billeteras digitales (red de interoperabilidad Yape/Plin/BCRP), erradicando el fraude por captura de pantalla falsa ("el yapazo") mediante **códigos QR dinámicos validados criptográficamente en tiempo real (Webhooks HMAC)** y aislando el patrimonio del titular a través de **cuentas de dinero electrónico segregadas (EEDE Ligo Connect - Ley N° 29985)**.

---

## 2. Equipo de Trabajo

| Integrante | Usuario de GitHub | Rol en el Proyecto |
| :--- | :--- | :--- |
| **Álvaro** | [@alvaro9rqc](https://github.com/alvaro9rqc) | Coordinador Técnico & Arquitectura Backend |
| **Denise Huacani** | [@DeniseHuacani](https://github.com/DeniseHuacani) | Seguridad, Webhooks & RBAC Móvil |
| **Samuel Hancco** | [@shanccom](https://github.com/shanccom) | Tiempo Real (WebSockets), Inventario & Compliance RUS |
| **Mauricio Barrios** | [@mbarrios28](https://github.com/mbarrios28) | UI/UX Numpad POS & Automatización QA E2E |
| **Fabrizio Pacheco** | [@FabbPP](https://github.com/FabbPP) | Arquitectura Hexagonal, BaaS Ligo & Persistencia Offline |

---

## 3. Cronograma Oficial y Diagrama de Gantt

El proyecto se ejecuta en un ciclo intensivo de 4 semanas, desde el **13 de noviembre de 2026** hasta la presentación y entrega final el **10 de diciembre de 2026**:

```mermaid
gantt
    title Cronograma de Ejecución: ERP Móvil para Microcomerciantes
    dateFormat  YYYY-MM-DD
    axisFormat  %d/%m
    section Fase 1: BDD y Arquitectura
    [BDD-01] Onboarding y Perfil Comerciante  :done, bdd1, 2026-11-13, 2026-11-15
    [BDD-02] POS Móvil y Cobro Rápido         :done, bdd2, 2026-11-14, 2026-11-16
    [BDD-03] Inventario y Alertas Stock       :done, bdd3, 2026-11-14, 2026-11-17
    [BDD-04] Cuentas Corrientes y Fiados      :done, bdd4, 2026-11-15, 2026-11-17
    [ADR-01] Arquitectura Hexagonal & Offline :done, adr1, 2026-11-16, 2026-11-18
    section Fase 2: Dominio y Core
    [CORE-01] Modelado de Entidades Puras     :active, c1, 2026-11-19, 2026-11-21
    [CORE-02] Turnos de Caja y Arqueo Ciego   :c2, 2026-11-20, 2026-11-22
    [CORE-03] Venta Rápida y Descuento Stock  :c3, 2026-11-21, 2026-11-23
    [CORE-04] Control de Líneas de Crédito    :c4, 2026-11-22, 2026-11-24
    section Fase 3: FinTech BaaS
    [BAAS-01] Cliente API Ligo Cuentas        :f1, 2026-11-25, 2026-11-28
    [BAAS-02] Generador QR Dinámico BCRP      :f2, 2026-11-26, 2026-11-29
    [SEC-01] Webhooks Firma HMAC Anti-Fraude  :f3, 2026-11-27, 2026-11-30
    [SEC-02] Canal Push / WebSockets Pantalla :f4, 2026-11-28, 2026-11-30
    section Fase 4: Mobile POS
    [MOB-01] Interfaz Numpad POS Táctil       :m1, 2026-12-01, 2026-12-03
    [MOB-02] Base de Datos Embebida SQLite    :m2, 2026-12-02, 2026-12-04
    [MOB-03] Motor de Cola Sincronización     :m3, 2026-12-03, 2026-12-05
    [MOB-04] RBAC Asimétrico Dueño/Empleado   :m4, 2026-12-04, 2026-12-06
    section Fase 5: QA & Cierre
    [TAX-01] Guardián Topes Nuevo RUS (80%)   :q1, 2026-12-07, 2026-12-08
    [QA-01] Automatización BDD E2E & CI/CD    :q2, 2026-12-08, 2026-12-09
    [DOC-01] Sustentación Final y Cierre      :q3, 2026-12-09, 2026-12-10
```

### Hitos del Repositorio (Milestones):
1. **Hito 1: BDD y Arquitectura Base** (Límite: 18 de noviembre de 2026)
2. **Hito 2: Core de Dominio y Casos de Uso** (Límite: 24 de noviembre de 2026)
3. **Hito 3: FinTech BaaS y Validación Anti-Fraude** (Límite: 30 de noviembre de 2026)
4. **Hito 4: Cliente Móvil POS y Sincronización Offline** (Límite: 06 de diciembre de 2026)
5. **Hito 5: QA, E2E y Presentación Final** (Límite: **10 de diciembre de 2026**)

---

## 4. Pilares de la Solución

1. **Anti-Fraude "Yapazo" Activo:** Sustitución de QR estáticos por QR dinámicos de transacción única. Confirmación instantánea en el dispositivo del dependiente por Webhook bancario sin depender de capturas de pantalla.
2. **Seguridad y Privacidad Asimétrica (RBAC):** El empleado solo digita monto y ve confirmaciones; no puede ver saldos acumulados, métricas históricas ni efectuar retiros.
3. **Dinero Electrónico Segregado (BaaS Ligo Connect):** Cumplimiento de la Ley SBS N° 29985. Cuentas con CCI independiente por comerciante. Cero intermediación de fondos por la empresa de software.
4. **Previsibilidad Económica:** Modelo de suscripción SaaS plano (S/ 20.00/mes) frente a las comisiones del 2.95% a 4.5% de terminales POS o billeteras comerciales.
5. **Guardián Nuevo RUS:** Monitor de facturación mensual que previene recategorizaciones forzosas ante la SUNAT notificando al alcanzar el 80% de los límites impositivos (S/ 5,000 / S/ 8,000).

---

## 5. Compilación del Informe del Estado del Arte

El informe académico del Estado del Arte ha sido desarrollado bajo los estándares de redacción de EPIS-UNSA utilizando **Typst**:

```bash
# Compilar el informe en formato PDF
typst compile report.typ output.pdf
```
