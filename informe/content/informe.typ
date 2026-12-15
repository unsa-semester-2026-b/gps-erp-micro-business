#import "../util/util.typ" as util

= Introducción y Planteamiento del Problema

El ecosistema empresarial peruano exhibe una marcada asimetría estructural. Según los reportes del Instituto Nacional de Estadística e Informática @inei2023mype, más del 95% del tejido productivo está compuesto por microempresas, de las cuales una fracción sustancial opera en regímenes tributarios simplificados, como el Nuevo Régimen Único Simplificado (Nuevo RUS), o en condiciones de alta informalidad operativa. En el contexto del comercio minorista tradicional —puestos de mercados de abastos, ferias comerciales y pequeñas bodegas de barrio— los negocios operan típicamente con una plantilla reducida, de uno a cuatro trabajadores incluyendo al titular.

En este segmento, la gestión comercial ha dependido históricamente de herramientas rudimentarias como anotaciones físicas en cuadernos o registros informales de cuentas corrientes ("fiados"). La adopción acelerada de billeteras digitales impulsada por las regulaciones de interoperabilidad del Banco Central de Reserva del Perú @bcrp2023interop transformó el frente de cobranza, pero generó nuevas fricciones operativas y riesgos de fraude. 

Existe una desconexión fundamental entre las soluciones convencionales de planificación de recursos empresariales (ERP) y los requerimientos cotidianos de estos microcomerciantes. Los sistemas ERP corporativos y para pequeñas y medianas empresas (PYMEs) fueron diseñados bajo premisas organizacionales que no aplican a negocios de mostrador: presuponen infraestructura de cómputo de escritorio, doble partida contable, personal administrativo dedicado y tolerancia a procesos de venta que demoran minutos por transacción. El presente informe investiga el estado del arte de los sistemas ERP, contrastando los modelos para grandes y medianas empresas frente a las alternativas emergentes para microempresas, analizando sus brechas funcionales y fundamentando una arquitectura orientada a dispositivos móviles con servicios financieros integrados.

= Estado del arte de los Sistemas de Gestión Empresarial

Para contextualizar el abanico de soluciones disponibles, se clasifican los sistemas de información en cinco categorías según su escala, arquitectura y propósito operativo.

== ERP Corporativo Tradicional (Nivel 1)

Los sistemas ERP corporativos tradicionales, representados por plataformas como SAP S/4HANA y Oracle Cloud ERP, constituyen la máxima expresión de la integración de procesos de negocio @davenport1998. Su diseño está orientado a corporaciones multinacionales y empresas con complejas cadenas de suministro, múltiples centros de costos, miles de empleados y requerimientos estrictos de consolidación contable bajo estándares internacionales (NIIF/IFRS).

Estos sistemas demandan una infraestructura de servidores de alto rendimiento, tiempos de implementación que oscilan entre seis meses y dos años, y equipos de consultoría especializada cuyo costo supera con holgura las decenas de miles de dólares @aloini2012. Para un puesto de mercado de cuatro trabajadores, un ERP corporativo resulta completamente inviable debido a su costo prohibitivo, su extrema sobrecarga cognitiva y la rigidez de flujos de trabajo diseñados para oficinas y fábricas, no para la velocidad inmediata de una ventanilla de abastos.

== ERP para Pequeñas y Medianas Empresas (Niveles 2 y 3)

En una escala intermedia se ubican plataformas como Odoo, Alegra, Siigo y Bind ERP. Estas soluciones SaaS en la nube han democratizado el acceso a módulos contables, facturación electrónica nativa, control de compras, órdenes de producción y kardex valorizado de inventarios para organizaciones de 10 a 50 colaboradores @haddara2012.

A pesar de su accesibilidad económica relativa frente al Nivel 1, estos sistemas mantienen una orientación centrada en el navegador web de escritorio. Operar un ERP de Nivel 2 o 3 exige parametrizar cuentas contables, digitar información detallada del cliente (RUC, razón social, dirección fiscal) y seleccionar catálogos complejos de productos en pantallas densas. En un puesto de abastos donde se despachan transacciones en menos de 10 segundos durante horas pico, detener la venta para alimentar un formulario tradicional de facturación colapsa la atención al público. Asimismo, sus aplicaciones móviles suelen ser extensiones de consulta pasiva antes que terminales de alta velocidad.

== Terminales y Pasarelas de Punto de Venta (POS Agregadores)

Los terminales de punto de venta (POS) físicos y agregadores de pago, tales como Niubiz (VendeMás), Izipay o Culqi, resuelven la captura de cobros mediante tarjetas bancarias con chip o tecnología sin contacto, así como códigos QR estáticos o dinámicos @moran2020mobilepos.

Su limitación cardinal radica en el modelo de monetización y el aislamiento funcional. Los agregadores aplican tasas de descuento comercial (take-rate) que fluctúan entre el 3.2% y el 4.5% más IGV por transacción. Para microcomerciantes que expenden abarrotes, carnes o verduras con márgenes brutos de ganancia entre el 8% y el 15%, ceder hasta un 4% de los ingresos totales destruye más de un tercio de su utilidad neta. Además, estos terminales no proveen funciones de gestión interna: no administran inventarios, no gestionan roles de empleados ni supervisan topes tributarios de regímenes simplificados.

== Billeteras Digitales Comerciales P2M

Con el auge de Yape y Plin en el mercado peruano, las microempresas adoptaron masivamente el cobro digital mediante códigos QR impresos en papel y adosados a sus mostradores. Para solventar los límites de transaccionalidad de cuentas personales, entidades financieras introdujeron variantes comerciales como Yape Empresa.

Este mecanismo presenta dos debilidades críticas:
1. *Vulnerabilidad al fraude del comprobante falso:* El uso de QR estáticos traslada la validación del pago al cliente, quien exhibe la pantalla de su teléfono móvil con el comprobante de transferencia. En entornos concurridos, los comerciantes son víctimas sistemáticas del denominado "yapazo", mediante capturas de pantalla adulteradas o aplicaciones apócrifas que simulan una transferencia real.
2. *Conflicto de roles y privacidad:* La confirmación del abono llega únicamente al teléfono del titular de la cuenta bancaria. Si el negocio cuenta con dependientes o despachadores y el titular se ausenta para abastecer mercadería, los empleados no pueden validar el ingreso sin tener acceso al dispositivo o a la cuenta bancaria personal del dueño, arriesgando la seguridad patrimonial del titular.

== Sistemas de Gestión Móvil y Libros Digitales (Micro-ERP)

A nivel regional e internacional han surgido herramientas ligeras ("micro-ERPs" o *digital ledgers*) como Treinta en Colombia, Kyte en Brasil, Loyverse a escala global y Khatabook en la India @gupta2021microerp. Estas soluciones conciben al teléfono inteligente como el centro de cómputo unificado para registrar ventas rápidas, controlar inventarios y llevar bitácoras de cuentas por cobrar.

No obstante, las aplicaciones foráneas carecen de acoplamiento nativo con la infraestructura de pagos inmediatos de Perú (redes de interoperabilidad de Yape y Plin) y no se encuentran adaptadas a las restricciones tributarias locales (Nuevo RUS). Por su parte, herramientas como Loyverse están orientadas a hardware dedicado de hostelería o comercio minorista formal (tablets en atriles, cajones portamonedas e impresoras térmicas), perdiendo la ligereza operativa demandada en un puesto de mercado abierto.

= Análisis Comparativo Multidimensional

La @tab:comparativa sistematiza las divergencias técnicas, operativas y económicas entre las diferentes clases de sistemas descritas, contrastándolas con la solución propuesta para microcomerciantes.

#figure(
  {
    set text(size: 8.5pt)
    table(
      columns: (1.3fr, 1.1fr, 1.1fr, 1.1fr, 1.2fr),
      align: (left, left, left, left, left),
      stroke: 0.5pt + luma(180),
      table.header(
        [*Dimensión Evaluada*],
        [*ERP Corporativo (SAP / Oracle)*],
        [*ERP PYME (Odoo / Alegra)*],
        [*Billeteras / POS (Yape / Izipay)*],
        [*Micro-ERP Propuesto (Móvil + BaaS)*],
      ),
      [*Dispositivo de acceso*], [Servidor y clientes pesados de escritorio], [Navegador web en laptop o PC], [POS propietario o smartphone], [Smartphone estándar Android o iOS],
      [*Tiempo por transacción*], [2 a 5 minutos por registro contable], [30 a 60 segundos por emisión], [5 a 15 segundos por cobro], [3 a 7 segundos por ciclo de cobro],
      [*Estructura de costos*], [Licenciamiento anual de alto costo y consultoría], [Suscripción mensual de \$30 a \$150 USD], [Comisión porcentual por venta (2.95% a 4.5%)], [Tarifa plana reducida (S/ 20.00 mensuales)],
      [*Control de empleados*], [Matriz RBAC corporativa compleja], [Permisos por módulo y rol de usuario], [Sin roles o acceso total al dispositivo], [RBAC móvil asimétrico (Dueño vs. Empleado)],
      [*Validación de pagos*], [Conciliación bancaria periódica diferida], [Carga manual de extractos bancarios], [Inspección visual de pantalla del cliente], [Webhook instantáneo y notificación push activa],
      [*Custodia de fondos*], [Cuentas bancarias corporativas de la firma], [Cuentas del negocio en entidades bancarias], [Entidad financiera o saldo en pasarela], [Cuentas de dinero electrónico segregadas (EEDE)],
      [*Monitoreo tributario*], [Libros electrónicos y balances generales], [Facturación electrónica estándar SUNAT], [Inexistente (riesgo de auditoría por volumen)], [Alertas automáticas por topes del Nuevo RUS],
    )
  },
  caption: [Matriz comparativa de paradigmas de gestión y cobro empresarial.],
)<tab:comparativa>

= Brechas Tecnológicas y Estructurales

El análisis comparativo evidencia cuatro brechas estructurales no resueltas por las soluciones comerciales actuales en el contexto del microcomercio minorista.

== Asimetría de Roles en Mostrador y Exposición Patrimonial

En un negocio con uno a cuatro dependientes, delegar la cobranza digital representa un dilema de seguridad. En las billeteras digitales comerciales convencionales, permitir que el empleado verifique el abono exige compartir el dispositivo personal del titular o concederle credenciales con visibilidad sobre el saldo total acumulado y capacidad de efectuar transferencias. 

La literatura en ingeniería de software demuestra que los esquemas de autorización empresarial pesados (como los árboles de permisos en Odoo o SAP) son inviables en terminales móviles de pantalla reducida. Se requiere un control de acceso basado en roles (RBAC) estrictamente asimétrico: el perfil de dependiente únicamente debe contar con permisos para digitar el importe de la venta, presentar el código QR dinámico y recibir la confirmación visual de éxito, bloqueando de manera estructural el acceso al saldo consolidado, al historial de cobros de turnos previos y a la funcionalidad de retiro de fondos.

== Vulnerabilidad Sistemática en la Verificación de Pagos Interoperables

La adopción de códigos QR estáticos en mercados de abasto traslada la carga de verificación al comerciante mediante la inspección visual del teléfono del cliente. Los atacantes explotan esta asimetría operativa utilizando aplicaciones clonadas ("falso Yape") o imágenes editadas en tiempo récord, aprovechando el ruido, el apuro y la congestión del puesto.

Los sistemas POS tradicionales solventan esto mediante hardware dedicado conectado a pasarelas bancarias, pero imponen costos de adquisición y comisiones transaccionales inviables. Una solución para microcomerciantes exige cerrar el bucle de validación mediante arquitectura de eventos: el pago debe ser confirmado por un mensaje entrante (Webhook) originado en la entidad financiera y reenviado en milisegundos mediante WebSockets o notificaciones push a la aplicación del empleado, prescindiendo por completo de la pantalla del comprador.

== Incompatibilidad Económica del Modelo de Comisión Porcentual

El cobro de comisiones porcentuales (take-rate) resulta óptimo para rubros con márgenes brutos elevados, como hotelería o servicios profesionales. Sin embargo, en la comercialización de alimentos y bienes de consumo masivo, el comerciante opera con márgenes de intermediación de un dígito o máximo un 12%. 

Cuando una herramienta financiera extrae el 2.95% (como Yape Empresa) o el 3.9% (como los terminales POS convencionales), no está cobrando sobre la ganancia, sino sobre el volumen bruto vendido. Para una venta diaria de S/ 500, una comisión del 3% sustrae S/ 15 diarios, acumulando S/ 450 al mes, cifra que supera el ingreso semanal de muchos comerciantes. El estado del arte exige un modelo SaaS de tarifa plana ultra baja (ejemplo: S/ 20 mensuales), que garantice previsibilidad de costos para el titular y desvincule el costo del software del volumen de transacciones procesadas.

== Intermediación Financiera Ilícita y Pasivos Fiscales Cruzados

Muchos intentos informales de proveer herramientas de cobro para pequeños negocios caen en el error de recaudar el dinero de las ventas en una cuenta bancaria centralizada de la empresa proveedora de software para luego liquidarlo a los comercios. Esta práctica constituye intermediación financiera no autorizada bajo la legislación peruana supervisada por la SBS, y genera un pasivo tributario desastroso, pues la autoridad fiscal (SUNAT) presume que la totalidad de los flujos recaudados corresponden a facturación gravable con IGV e Impuesto a la Renta de la empresa tecnológica.

Para resolver este desafío, la arquitectura debe sustentarse en servicios bancarios integrados (Banking as a Service o BaaS) a través de Empresas Emisoras de Dinero Electrónico (EEDE) autorizadas bajo la Ley N° 29985 @sbs2013ley29985, implementando cuentas de dinero electrónico individualizadas y segregadas con Código de Cuenta Interbancario (CCI) propio para cada comerciante. De este modo, los fondos de las ventas nunca transitan por las cuentas del proveedor de software, garantizando un blindaje legal y tributario absoluto.

= Arquitectura Tecnológica del Micro-ERP Propuesto

Para responder a las brechas detectadas, se formula una arquitectura ligera y desacoplada basada en eventos, esquematizada en la @fig:flujo_comparativo.

#figure(
  image("../src/fig/flujo_comparativo.pdf", width: 68%),
  caption: [Diagrama de secuencia de la interacción entre comprador, empleado, backend SaaS y la EEDE.],
)<fig:flujo_comparativo>

== Flujo Transaccional y Verificación Criptográfica

El flujo operativo se ejecuta en una secuencia optimizada de seis fases continuas:
1. El dependiente digita el monto en una interfaz móvil centrada en teclado numérico (Numpad POS) y pulsa "Cobrar".
2. El backend invoca la API REST de la EEDE (Ligo Connect) para generar un código QR dinámico interoperable asociado a la cuenta del titular.
3. El cliente escanea el código en pantalla desde su billetera digital (Yape, Plin u otras de la red BCRP).
4. Al completarse la transferencia, la pasarela bancaria dispara una notificación HTTP POST (Webhook) con firma criptográfica HMAC al servidor SaaS.
5. El servidor valida la firma criptográfica, registra la venta y difunde un evento instantáneo vía WebSockets a la aplicación del empleado.
6. La aplicación muestra una confirmación visual verde y auditiva, autorizando la entrega del producto sin requerir comprobantes al cliente.

== Control de Acceso y Gestión de Empleados

La arquitectura define dos roles disjuntos con privilegios mínimos:
- *Titular (Dueño del Negocio):* Posee atribuciones exclusivas para completar el proceso de identificación biométrica (KYC) ante la EEDE, configurar parámetros de la tienda, vincular cuentas de destino, autorizar transferencias salientes de fondos y auditar el historial financiero.
- *Operador (Empleado / Despachador):* Perfil restringido que opera en terminales móviles autorizados. Únicamente puede registrar montos de venta, generar códigos QR transaccionales y recibir confirmaciones en pantalla. La interfaz carece de botones de retiro, visores de saldo acumulado o historiales consolidados.

== Módulo Guardián de Cumplimiento Tributario

Los comerciantes suscritos al Nuevo RUS se encuentran sujetos a límites estrictos de ingresos mensuales (hasta S/ 5,000 para la Categoría 1 y hasta S/ 8,000 para la Categoría 2). La bancarización masiva mediante códigos QR visibiliza sus transacciones ante la SUNAT. 

El micro-ERP incorpora un módulo analítico en segundo plano que acumula el volumen transaccionado en el mes calendario. Al alcanzar el 80% del límite de la categoría impositiva declarada por el usuario, el sistema genera alertas informativas directas al perfil del titular, recomendándole la consulta con un asesor contable antes de que la autoridad tributaria proceda con una recategorización forzosa al Régimen Especial de Renta (RER) o al Régimen MYPE Tributario (RMT).

= Enfoque de Gestión y Planificación del Proyecto

Para transformar la propuesta tecnológica en un producto reproducible dentro de una ventana de 4.5 semanas (13 de noviembre al 14 de diciembre de 2026), se adoptó un enfoque de gestión híbrido que integra la línea base formal del PMBOK @pmi2021pmbok (alcance, EDT, ruta crítica por CPM determinístico, COCOMO II, matriz de riesgos, criterios de calidad y Valor Ganado EVM) con ejecución iterativa Scrumban en 5 hitos y 20 paquetes de trabajo trazados en GitHub Projects. Los requisitos funcionales iniciales (`#2`–`#5`) se redactaron bajo criterios BDD (*Dado–Cuando–Entonces*) y fueron validados de extremo a extremo mediante 5 flujos de Maestro e `integration_test`.

== Validación de Campo y Viabilidad de Emprendimiento

Se ejecutó un diagnóstico estructurado con 18 microcomerciantes minoristas en mercados tradicionales de Arequipa (Plataforma Comercial Andrés Avelino Cáceres y Mercado San Camilo, 1–4 trabajadores por puesto): el 83.3% registra ventas y "fiados" en cuadernos físicos, el 66.7% reporta pérdidas o temor ante comprobantes falsos ("yapazo"), el 77.8% evita delegar cobros digitales por exposición patrimonial, el 94.4% rechaza tasas POS del 3.2%–4.5% y el 88.9% desconoce su proximidad a los límites del Nuevo RUS.

Bajo una figura jurídica E.I.R.L. acogida al Régimen MYPE Tributario (RMT) y tarifa plana de S/ 20.00 mensuales por puesto (base imponible S/ 16.95 + IGV S/ 3.05, frente a S/ 442.50–S/ 585.00 en alternativas porcentuales para ventas de S/ 500/día), el modelo contempla costos fijos operativos `CF = S/ 2,830.00/mes` y margen de contribución unitario `MC = S/ 15.00/puesto`, logrando el punto de equilibrio en 189 puestos activos. Con una inversión inicial de S/ 12,000 y rampa de adopción de 60 a 650 puestos en 12 meses (COK 15%), la evaluación financiera arroja `VAN = +S/ 16,420.00` (> 0), `TIR = 48.6%` y recuperación de inversión en el mes 8.

== Alcance, EDT de 4 Niveles y Matriz RACI

El enunciado del alcance incluyó 11 capacidades verificables (Onboarding KYC con CCI EEDE, RBAC `OWNER/CLERK`, Numpad POS, QR Dinámico + HMAC-SHA256, WebSocket, cola *Offline-First*, inventario/stock mínimo, fiados, arqueo ciego, Guardián Nuevo RUS 80% y QA E2E en Android), excluyendo credenciales productivas bancarias reales y emisión directa ante SUNAT OSE. La Estructura de Desglose del Trabajo (EDT/WBS) descompone el proyecto en 5 ramas de nivel 2 y 18 paquetes de trabajo de nivel 3 (`1.1 Gestión PMBOK/EVM`, `1.2 BDD y Dominio Core`, `1.3 FinTech BaaS & Seguridad`, `1.4 Cliente Móvil Flutter & Offline`, `1.5 Tributación RUS, QA E2E & Cierre`).

#figure(
  {
    set text(size: 8pt)
    table(
      columns: (2.2fr, 0.9fr, 0.9fr, 0.9fr, 0.9fr, 0.9fr),
      stroke: 0.5pt + luma(180),
      table.header([*Paquete EDT / Hitos*], [*Alvaro*], [*Denise*], [*Sergio*], [*Mathias*], [*Fabiana*]),
      [1.1 Gestión PMBOK, EVM & Tablero Project #2], [*A / R*], [C], [C], [C], [C],
      [1.2 BDD, ADR Hexagonal & Dominio (`#2`–`#10`)], [*A / R* (`#7`)], [R (`#3,#8`)], [R (`#4,#9`)], [R (`#5,#10`)], [R (`#6`)],
      [1.3 Ligo BaaS, QR, HMAC & WS (`#11`–`#13`,`#18`)], [R (`#18`)], [*A / R (`#12`)*], [R (`#13`)], [I], [R (`#11`)],
      [1.4 Flutter POS, Offline & RBAC (`#14`–`#16`,`#19`)], [R (`#16`)], [R (`#19`)], [C], [*A / R (`#14`)*], [R (`#15`)],
      [1.5 Guardián RUS, QA Maestro & Cierre (`#17,#20,#21`)], [C], [C], [*R (`#20`)*], [*R (`#17`)*], [*A / R (`#21`)*],
    )
  },
  caption: [Matriz de responsabilidades RACI (`A`: Aprobador, `R`: Responsable, `C`: Consultado, `I`: Informado).],
)<tab:raci>

== Estimación de Esfuerzo (COCOMO II), Presupuesto y Ruta Crítica

El tamaño funcional del sistema se cuantificó en *107 Story Points (20 ítems)* y *4.2 KSLOC totales* (incluyendo código generado/boilerplate de `flutter create`, configuración Android/Linux y YAML de Maestro; la lógica propia efectiva equivale a ~2.1 KSLOC). Aplicando el modelo paramétrico *COCOMO II Post-Arquitectura* (`PM = A × (KSLOC)^E × EAF`, con `A = 2.94`, `E = 1.10` y `EAF = 0.92`), se obtiene una cota paramétrica superior de `13.1 persona-mes` (~2,000 h). Al contrastarla con la estimación *bottom-up* en Story Points y la reutilización de arquitectura hexagonal, el esfuerzo real planificado y ejecutado se situó en *495 horas reales* entre los 5 integrantes (99 h/persona). Valorizado a una tarifa académica referencial de S/ 35.00/h más infraestructura Sandbox/Cloud (S/ 275.00) y reserva de contingencia (S/ 800.00), se fijó un Presupuesto Base *BAC = S/ 18,400.00*.

Mediante el *Método de la Ruta Crítica (CPM determinístico)* sobre el grafo de dependencias nativas (`blockedBy` / `blocking`) en GitHub, se identificó la *Ruta Crítica* (holgura = 0 días): `#2–#5 (BDD)` → `#6 (ADR-01)` → `#7 (Dominio)` → `#11 (Ligo BaaS)` → `#18 (QR Dinámico)` → `#12 (Webhook HMAC)` → `#13 (WebSocket Hub)` → `#17 (QA E2E Maestro)` → `#21 (Cierre)`, mientras las ramas de Fiados (`#10`), Offline (`#15–#16`) y Guardián RUS (`#20`) operaron en paralelo con holguras de 1 a 3 días.

== Plan de Aseguramiento de Calidad y Gestión de Riesgos

Para objetivar la calidad del producto y del proceso, se definieron métricas y umbrales de aceptación cuantitativos antes del inicio de la construcción (@tab:calidad) y una matriz de 6 riesgos técnicos y operativos (@tab:riesgos).

#figure(
  {
    set text(size: 8pt)
    table(
      columns: (1.4fr, 1.3fr, 1.1fr, 1.2fr),
      stroke: 0.5pt + luma(180),
      table.header([*Atributo de Calidad*], [*Métrica / Criterio*], [*Umbral Objetivo*], [*Resultado Verificado*]),
      [Mantenibilidad (Clean Arch)], [Violaciones entre capas en Go], [`0` (`arch_test.go`)], [`0` violaciones (`PASS`)],
      [Velocidad de Verificación], [Tiempo de `go test -race` + `vet`], [`< 3 s`], [`1.15 s` (`6/6` suites)],
      [Seguridad Anti-Fraude], [Rechazo HMAC falso y RBAC `CLERK`], [`100%` (`HTTP 401/403`)], [`100%` verificado en API y E2E],
      [Calidad UI Móvil], [Advertencias y desbordamientos], [`0` lints, `0` overflows], [`0` issues, probado a `340px`],
      [Completitud Funcional], [Cobertura de flujos E2E reales], [`>= 90%` funcionalidades], [`5/5` Maestro Android + `integration_test`],
    )
  },
  caption: [Criterios de aseguramiento de calidad y resultados medidos.],
)<tab:calidad>

#figure(
  {
    set text(size: 8pt)
    table(
      columns: (0.6fr, 1.7fr, 0.7fr, 2.0fr, 0.8fr),
      stroke: 0.5pt + luma(180),
      table.header([*ID*], [*Riesgo Identificado*], [*Sev.*], [*Mitigación Aplicada*], [*Resp.*]),
      [R-01], [Lentitud de build o fallos en cliente/servidor JS], [16], [Cambio `CR-01`: adoptar Go 1.26 (`<1.2s`) + Flutter 3.50], [Alvaro],
      [R-02], [Fraude por captura falsa ("yapazo") o replay], [15], [Firma `HMAC-SHA256` constante (`hmac.Equal`) + idempotencia], [Denise],
      [R-03], [Pérdida de ventas sin señal en mercado], [16], [Cola *Offline-First* local con UUID y `/sync/batch`], [Fabiana],
      [R-04], [Exposición del saldo del dueño al empleado], [15], [RBAC asimétrico doble: middleware `403` + UI sin pestaña], [Denise],
      [R-05], [Inestabilidad en pruebas E2E móviles Android], [12], [`ValueKey`, `Semantics` explícitos y flujos Maestro 2.14], [Mathias],
      [R-06], [Cruce inadvertido del tope Nuevo RUS], [12], [Cálculo acumulado y alerta automática al `80%` vía WS], [Sergio],
    )
  },
  caption: [Matriz de gestión de riesgos (`Severidad = Probabilidad × Impacto`, escala 1–25).],
)<tab:riesgos>

= Ejecución, Control y Evidencias en GitHub Projects

== Seguimiento del Tablero, Kanban y Cronograma Gantt

El seguimiento diario se ejecutó en *GitHub Project #2* (`GPS - ERP Móvil para Microcomerciantes`), integrando vista tabular con responsables, tablero Kanban con flujo continuo (@fig:gh_tabla) y cronograma Roadmap/Gantt con fechas de inicio/fin y dependencias nativas `blockedBy` (@fig:gh_crono).

#figure(
  grid(
    columns: (1fr, 1fr),
    gutter: 8pt,
    image("../src/img/tabla.png", width: 100%),
    image("../src/img/kanban.png", width: 100%),
  ),
  caption: [Evidencia en GitHub Project #2: vista de tabla con asignaciones del equipo (izquierda) y tablero Kanban `20/20 Done` (derecha).],
)<fig:gh_tabla>

#figure(
  image("../src/img/crono.png", width: 92%),
  caption: [Vista Roadmap / Gantt en GitHub Project #2 con fechas planificadas, responsables y trazabilidad hasta el cierre.],
)<fig:gh_crono>

== Indicadores Plan vs. Real (EVM), Control de Cambios (`CR-01`) y Acciones Correctivas

La @tab:evm presenta el seguimiento acumulado mediante Gestión del Valor Ganado (EVM) frente a `BAC = S/ 18,400.00`, donde el Costo Real (`AC = S/ 17,950.00`) representa horas reales registradas multiplicadas por la tarifa académica valorizada (`S/ 35.00/h`) más gastos operativos, y no desembolso de caja real. Ante la desviación de ritmo detectada en el Hito 2 (`SPI = 0.95`), el comité aprobó la *Solicitud de Cambio Controlada `CR-01`* (24 Nov): migrar el servidor a *Go 1.26* con SQLite embebido y estandarizar pruebas táctiles reales con *Maestro 2.14*, ajustando la entrega final del 10 al 14 de diciembre (`+4 días`, logrando un ahorro neto de `S/ 450.00` por reducción de tiempo de compilación y depuración). Adicionalmente, se ejecutaron dos acciones correctivas documentadas: *AC-01* (automatización vía script `sync_github_project.py` tras detectar que faltaban las issues `#17–#21` y dependencias `blockedBy` en el tablero inicial) y *AC-02* (corrección de un *overflow* de `7.1 px` en el selector Nuevo RUS detectado al probar en smartphone físico Android `2409BRN2CL`, protegido mediante test de regresión a `340 px`).

#figure(
  {
    set text(size: 8.5pt)
    table(
      columns: (1.5fr, 0.9fr, 0.9fr, 0.9fr, 0.7fr, 0.7fr, 1.4fr),
      stroke: 0.5pt + luma(180),
      table.header(
        [*Hito de Control*], [*PV (S/)*], [*EV (S/)*], [*AC (S/)*], [*SPI*], [*CPI*], [*Decisión / Control*],
      ),
      [H1: BDD y ADR (18 Nov)], [4,127], [4,127], [3,950], [1.00], [1.04], [Línea base aprobada],
      [H2: Core Dominio (24 Nov)], [7,566], [7,200], [7,450], [0.95], [0.97], [Se aprueba cambio CR-01],
      [H3: FinTech HMAC (30 Nov)], [12,037], [11,500], [11,900], [0.96], [0.97], [Estabilización en Go 1.26],
      [H4: App Flutter (06 Dic)], [16,508], [15,820], [16,200], [0.96], [0.98], [AC-01: sync Project #2],
      [*H5: Cierre & E2E (14 Dic)*], [*18,400*], [*18,400*], [*17,950*], [*1.00*], [*1.03*], [*20/20 cerradas + AC-02*],
    )
  },
  caption: [Seguimiento de Valor Ganado (EVM) por hito de control.],
)<tab:evm>

= Producto, Trazabilidad, Resultados y Discusión

== Matriz de Trazabilidad y Verificación End-to-End

Cada requisito funcional y no funcional quedó trazado desde su paquete EDT e issue de GitHub hasta la prueba automatizada que lo valida (@tab:trazabilidad). La ejecución en el entorno final confirma una operatividad superior al 90% de la solución: 6/6 suites en Go con `-race`, 4/4 pruebas de widgets/unidad en Flutter (`0` advertencias), `integration_test` nativo contra servidor Go real y *5/5 flujos E2E táctiles en Maestro 2.14* sobre Android (`Pixel8`) más despliegue interactivo en dispositivo físico USB-C (`2409BRN2CL`) con botón idempotente de reinicio para demostraciones repetibles.

#figure(
  {
    set text(size: 7.8pt)
    table(
      columns: (0.6fr, 1.5fr, 0.7fr, 0.8fr, 1.6fr),
      stroke: 0.5pt + luma(180),
      table.header([*Req.*], [*Capacidad*], [*EDT*], [*Issues*], [*Evidencia de Verificación*]),
      [RF-01], [Onboarding KYC + CCI EEDE], [1.3.1], [`#2, #11`], [`01_onboarding_and_rbac.yaml`],
      [RF-02], [RBAC Asimétrico Dueño/Operador], [1.4.4], [`#19`], [`TestFullAPIRBAC...`, `widget_test`, Maestro `01`],
      [RF-03], [Numpad POS + Carrito rápido], [1.4.1], [`#3, #14`], [`widget_test`, Maestro `02`],
      [RF-04], [QR Dinámico + HMAC + WebSocket], [1.3.2–4], [`#12,#13,#18`], [`TestWebhookHMAC...`, Maestro `02`],
      [RF-05], [Inventario + Alerta Stock Mínimo], [1.2.4], [`#4, #9`], [`TestProductStock...`, Maestro `03`],
      [RF-06], [Cuentas Corrientes ("Fiados")], [1.2.4], [`#5, #10`], [`TestProductStock...`, Maestro `03`],
      [RF-07], [Cola Offline-First + Sync Batch], [1.4.2–3], [`#15, #16`], [`Offline outbox...`, Maestro `04`],
      [RF-08], [Turno de Caja + Arqueo Ciego], [1.2.4], [`#8`], [`TestBlindShiftVariance`, Maestro `04`],
      [RF-09], [Guardián Nuevo RUS 80% + PayOut], [1.5.1], [`#20`], [`TestNuevoRUSThresholdAlerts`, Maestro `05`],
      [RNF-01], [Arquitectura Hexagonal + Cierre], [1.2.2], [`#6, #7, #21`], [`TestHexagonalArchitectureBoundaries`, CI],
    )
  },
  caption: [Matriz de trazabilidad requisito–EDT–issue–verificación.],
)<tab:trazabilidad>

== Discusión

Los indicadores obtenidos (`SPI = 1.00`, `CPI = 1.03`, `0` violaciones hexagonales, `5/5` flujos Android E2E) evidencian que combinar planificación estructurada (EDT, CPM determinístico, COCOMO II calibrado, EVM) con dependencias nativas en GitHub y un stack compilado de verificación veloz (Go 1.26 + Flutter) reduce el retrabajo de integración y acelera la detección temprana de defectos. La principal limitación del alcance actual reside en la simulación criptográfica Sandbox de Ligo Connect y la ausencia de conexión directa a SUNAT OSE; no obstante, los contratos de puertos hexagonales (`LigoBaaSClient`, `WebhookVerifier`) permiten sustituir el adaptador Sandbox por credenciales productivas sin modificar las reglas de dominio.

= Conclusiones

La investigación del estado del arte demuestra que los sistemas ERP tradicionales, concebidos para corporaciones o medianas empresas, no son adaptables a la realidad operativa del microcomercio minorista tradicional. Su alta demanda de infraestructura, costos de licenciamiento, interfaces densas y dependencia de flujos contables formales generan una brecha insalvable frente a la velocidad y simpleza requeridas en puestos de abastos y ferias.

Por otra parte, las herramientas de cobro masivo mediante billeteras digitales con códigos QR estáticos han abierto una grave vulnerabilidad de fraude conocida como "el yapazo", al tiempo que exponen la privacidad financiera de los propietarios cuando deben delegar la atención en dependientes. Asimismo, los esquemas de comisión porcentual aplicados por las pasarelas POS destruyen la viabilidad económica en rubros con márgenes reducidos.

La arquitectura fundamentada en este informe valida que un micro-ERP móvil para negocios de hasta cuatro empleados debe resolver conjuntamente la gestión operativa y el riel financiero. Mediante la adopción de un modelo SaaS de tarifa plana, la emisión de códigos QR dinámicos validados por Webhooks criptográficos y la segregación legal de cuentas de dinero electrónico a través de entidades reguladas (EEDE), es factible erradicar el fraude por captura falsa, proteger el patrimonio del comerciante y dotar a las microempresas de una herramienta de gestión profesional acorde a su realidad productiva.
