# **Plan de Implementación Técnica, Legal y Operativa: Aplicación POS para Mercados en Perú**

Documento estratégico para el despliegue comercial y tecnológico de la solución SaaS de cobro electrónico para comerciantes.

# **1\. Constitución de la Empresa Unipersonal (RUC 20\)**

## **Forma Societaria Recomendada**

Se establece como estructura jurídica óptima la **Empresa Individual de Responsabilidad Limitada (E.I.R.L.)**. Esta figura está diseñada para un único titular, limitando la responsabilidad patrimonial exclusivamente al capital aportado al negocio y protegiendo el patrimonio personal del fundador. Permite la obtención directa de un número de RUC que inicia con el dígito 20 sin la necesidad legal de incorporar socios, a diferencia de una Sociedad Anónima Cerrada (S.A.C.), la cual exige un mínimo de dos accionistas.

## **Objeto Social Sugerido**

Para garantizar una cobertura operativa amplia ante la SUNAT y entidades financieras, se define el siguiente objeto social:*"Desarrollo, comercialización, distribución, exportación e importación y licenciamiento de software, aplicaciones móviles, plataformas SaaS (Software as a Service) de gestión comercial, soluciones de procesamiento de datos, servicios de integración tecnológica conexos y consultoría informática general."*

## **Régimen Tributario**

La empresa podrá acogerse a una de las siguientes opciones según sus proyecciones de facturación, las cuales facultan la emisión de Boletas de Venta Electrónicas y Facturas Electrónicas por el cobro mensual de la aplicación:

* **Régimen MYPE Tributario (RMT):** Opción principal recomendada. Si los ingresos netos anuales no superan las 300 UIT, se efectúa un pago a cuenta mensual del Impuesto a la Renta equivalente al 1.0% de los ingresos netos, sumado al 18% correspondiente al Impuesto General a las Ventas (IGV).  
* **Régimen Especial de Renta (RER):** Válido para ingresos anuales de hasta S/ 525,000. Aplica una cuota del 1.5% sobre los ingresos netos mensuales por concepto de Impuesto a la Renta y 18% de IGV, con la particularidad de presentar declaraciones finales de carácter definitivo sin balance anual.

## **Proceso de Constitución**

El procedimiento de formalización se ejecutará siguiendo la secuencia estandarizada del Estado Peruano:

1. **Búsqueda y Reserva de Nombre:** Gestión en línea mediante el portal de la SUNARP para garantizar la disponibilidad de la denominación social.  
2. **Elaboración de la Actal Constitutiva (Minuta):** Definición del capital social, el estatuto de la E.I.R.L. y la designación del Titular-Gerente.  
3. **Tramitación vía SID-SUNARP / PRODUCE:** Envío digital de la minuta a través del Sistema de Intermediación Digital de la SUNARP o aprovechando la asesoría del Programa Nacional *Tu Empresa* del Ministerio de la Producción (PRODUCE). Este último mecanismo permite acceder a tarifas notariales preferenciales (tarifa social) cuando el capital aportado no supera 1 UIT.  
4. **Inscripción y Activación de RUC 20:** Otorgamiento de la Escritura Pública ante Notario, inscripción registral en la SUNARP y generación automática del RUC de la persona jurídica, con su correspondiente Sol Clave en la SUNAT.

---

# **2\. Asociación e Integración con Ligo (Ligo Connect)**

## **Marco Regulatorio de Ligo**

Ligo es la marca comercial operada por **Tarjetas Peruanas Prepago S.A.**, una Empresa Emisora de Dinero Electrónico (EEDE) autorizada, regulada y bajo supervisión directa de la Superintendencia de Banca, Seguros y AFP (SBS), cumpliendo con la Ley N.° 29985 (Ley para regular las características básicas del dinero electrónico).

## **Ventajas de Ligo Connect**

La solución B2B *Ligo Connect* permite a la empresa (RUC 20\) integrar mediante una sola arquitectura de API la apertura automatizada de cuentas de dinero electrónico segregadas e individuales para cada comerciante. Cada cuenta asignada posee un Código de Cuenta Interbancario (CCI) propio.

Esta estructura garantiza que el dinero de las ventas fluya directamente desde los clientes pagadores hacia la cuenta del comerciante, sin pasar por las cuentas bancarias de la empresa desarrolladora del software. Asimismo, elimina la exigencia de que el puesto de mercado deba constituir una empresa formal con RUC 20 para recibir pagos digitales.

## **Pasos para la Asociación Comercial**

| Fase | Acción | Detalle Entregable / Objetivo |
| :---- | :---- | :---- |
| **1\. Contacto B2B** | Acercamiento comercial | Presentación del proyecto SaaS enfocado en la digitalización de cobros en mercados de abasto. |
| **2\. Due Diligence** | Evaluación documental | Envío de Ficha RUC (activo y habida), Vigencia de Poder (no mayor a 30 días), DNI del Titular-Gerente y diagrama de flujo operativo del software. |
| **3\. Contratación** | Cierre de acuerdos | Firma del Contrato de Servicios Tecnológicos, fijando comisiones por cobro QR y tarifas de salida vía transferencias interbancarias. |
| **4\. Integración** | Entorno Sandbox | Asignación de credenciales (*API Keys*) en ambiente de pruebas para desarrollo, pruebas de estrés y certificación antes del pase a Producción. |

---

# **3\. Arquitectura y Flujo Operativo**

```
[Cliente Comprador] ---> (Escanea QR Yape/Plin) ---> [Ligo Connect]
                                                         |
                                                  (Webhook POST)
                                                         v
[Empleado / Puesto] <--- (Websockets/Push) <--- [Backend POS SaaS]
```

## **Fase A: Registro y Creación de Cuenta del Dueño (Onboarding KYC)**

1. El comerciante descarga la aplicación e introduce datos básicos (DNI, celular, correo electrónico).  
2. La aplicación despliega el flujo de validación de identidad exigido por la normativa SBS: captura fotográfica del DNI (anverso/reverso) y prueba de vida biométrica (selfie).  
3. El backend de la plataforma transmite los datos validados a la API de Ligo Connect, la cual genera de forma instantánea una cuenta de dinero electrónico segregada con su respectivo CCI.  
4. **Límites y Escalamiento Regulatorio (UIT 2026 \= S/ 5,500):**  
   * *Cuenta Simplificada:* Permite transacciones de hasta 0.6 UIT (S/ 3,300) por operación y un acumulado de 2.8 UIT (S/ 15,400) al mes.  
   * *Cuenta Comercio:* Si el flujo transaccional del puesto supera dichos umbrales, la app solicita completar datos de actividad económica para escalar los límites operativos.

## **Fase B: Creación del Perfil del Empleado**

1. El titular de la cuenta crea credenciales de subusuario desde su panel de administración para su personal de atención.  
2. **Matriz de Permisos:** El rol "Empleado/Vendedor" posee atribuciones exclusivas para ingresar montos, generar códigos QR dinámicos y visualizar la confirmación de pago del turno en pantalla. Se restringe estructuralmente el acceso al saldo acumulado, transferencias salientes y configuración de la cuenta.

## **Fase C: Flujo de Venta y Cobro con QR**

1. El comprador solicita pagar una compra (ejemplo: S/ 15.00) mediante billeteras digitales (Yape, Plin u otras apps bancarias).  
2. El empleado digita la cifra de S/ 15.00 en la interfaz del punto de venta y presiona "Cobrar".  
3. El backend realiza una petición a la API de Ligo Connect solicitando un QR dinámico interoperable asociado al saldo del dueño por S/ 15.00, recibiendo la imagen codificada y un identificador único (`transaction_id`).  
4. La app expone el QR en la pantalla del dispositivo para que el cliente lo escanee y efectúe el pago.

## **Fase D: Notificación en Tiempo Real**

1. Al acreditarse los fondos en la cuenta del titular, la infraestructura de Ligo dispara una notificación `HTTP POST` (Webhook) dirigida al endpoint del backend del POS con el payload: `STATUS: PAID`, monto, marca de tiempo y `transaction_id`.  
2. El servidor verifica la firma criptográfica del Webhook para descartar falsificaciones, actualiza el estado de la venta en la base de datos interna y transmite un evento inmediato (vía WebSockets o Firebase Cloud Messaging) a la pantalla del empleado y del dueño.  
3. Esta notificación visual en pantalla elimina la necesidad de depender de capturas de pantalla o mensajes SMS falsos.

## **Fase E: Transferencia y Retiro de Fondos**

1. Para disponer de sus fondos (hacia una cuenta Yape personal o CCI bancario), el dueño autentica su identidad en la app mediante código PIN o biometría dactilar/facial.  
2. Ingresa el monto a retirar y el destino de los fondos.  
3. El backend invoca el servicio de transferencias salientes (*PayOut*) de Ligo Connect, procesando la liquidación inmediata de los fondos durante las 24 horas del día.

---

# **4\. Modelo de Monetización y Tributación**

## **Separación Estricta de Flujos**

Para resguardar el cumplimiento tributario de la E.I.R.L., la arquitectura financiera opera bajo el principio de separación total de activos:

```
[Ventas del Comercio: S/ 8,000/mes] ----> Cuentas Segregadas Ligo (0% Tributación para la E.I.R.L.)
[Uso de Software: S/ 20.00/mes]     ----> Cuenta Bancaria E.I.R.L. (Sujeto a IGV e Renta)
```

* **Ingresos por Ventas de Comerciantes:** Fluyen exclusivamente a las cuentas de dinero electrónico del usuario. La empresa no percibe, intermedia ni custodia dichos fondos.  
* **Ingresos por Licenciamiento:** Constituidos únicamente por la tarifa plana mensual de S/ 20.00 cobrada por cada puesto de mercado activo.

## **Mecanismos de Recaudación de la Suscripción**

* **Modalidad 1 (Transferencia Directa o Yape Empresarial):** El cliente transfiere los S/ 20.00 mensuales a la cuenta de la E.I.R.L. Si al vencer el ciclo mensual transcurre un periodo de gracia de 3 días calendario sin registro de pago, la plataforma deshabilita automáticamente la función de generación de QR dinámicos.  
* **Modalidad 2 (Débito Recurrente Autorizado):** Siempre que el acuerdo con Ligo Connect lo contemple, se realiza un cargo automático mensual con débito a la cuenta del usuario, previa aceptación en los Términos y Condiciones del servicio.

## **Obligaciones Tributarias por el Cobro del Servicio**

| Concepto | Desglose sobre cuota de S/ 20.00 |
| :---- | :---- |
| **Base Imponible (Valor de Venta)** | S/ 16.95 |
| **IGV (18%)** | S/ 3.05 |
| **Precio de Venta Final** | S/ 20.00 |

Por cada suscripción mensual cobrada, la E.I.R.L. debe emitir de forma obligatoria un comprobante de pago electrónico:

* **Boleta de Venta Electrónica:** Emitida cuando el cliente opere con DNI o se encuentre bajo el Nuevo RUS y no requiera sustentar crédito fiscal.  
* **Factura Electrónica:** Emitida cuando el comerciante cuente con RUC activo y solicite deducir costo/gasto para efectos tributarios.

Esta emisión se gestiona mediante la integración del backend con un proveedor de servicios electrónicos (PSE/OSE) o a través del sistema SOL de la SUNAT.

---

# **5\. Gestión de Contingencias y Riesgos Operativos**

## **Caso 1: Cambio de Régimen Tributario del Comerciante**

* **Contexto:** Los comerciantes formantes del Nuevo RUS poseen límites de ingresos brutos (Categoría 1 hasta S/ 5,000/mes; Categoría 2 hasta S/ 8,000/mes). El uso intensivo de cobros digitales incrementa la bancarización de sus operaciones, lo que puede motivar notificaciones de la SUNAT para migrar al RER o al Régimen MYPE Tributario.  
* **Acción de la Empresa:** La empresa no asume responsabilidad contable sobre la situación fiscal de sus clientes. No obstante, para mantener la fidelización y prevenir reclamos, el software incorporará un sistema de alertas informativas que notificará al usuario al alcanzar el 80% del límite de su categoría impositiva, recomendando la consulta con un profesional contable.

## **Caso 2: Evasión Fiscal por Omisión de Comprobantes**

* **Contexto:** Que el comerciante no entregue boletas físicas o electrónicas por los productos que vende en su puesto de mercado.  
* **Acción de la Empresa:** La obligación legal de emitir comprobantes de pago por las ventas minoristas recae exclusivamente sobre el dueño del puesto. La aplicación actúa como una herramienta tecnológica de gestión de cobros y control transaccional interno. Los contratos estipularán de forma expresa que el uso del software no reemplaza la obligación tributaria del usuario ante la SUNAT.

## **Caso 3: Actividades Ilícitas (Fraude, Lavado de Activos o Estafas)**

* **Marco de Prevención:** La EEDE (Ligo) supervisa las transacciones mediante sus sistemas de Prevención del Lavado de Activos y Financiamiento del Terrorismo (PLAFT). Frente a operaciones inusuales o sospechosas, Ligo ejecuta el bloqueo preventivo de la cuenta y remite la información a la Unidad de Inteligencia Financiera (UIF-Perú).  
* **Protocolo Interno de Respuesta:**  
  1. Suspender temporalmente las credenciales del usuario en el panel administrativo del SaaS al recibir una notificación de alerta por parte de Ligo o detectar patrones de fraude.  
  2. Preservar los registros de auditoría del sistema (logs de conexión, direcciones IP, marcas de tiempo, datos de dispositivos y montos transaccionados).  
  3. Suministrar la información registrada únicamente en respuesta a requerimientos formales cursados por el Ministerio Público, Policía Nacional del Perú, Poder Judicial, UIF-SBS, SUNAT o el área de cumplimiento normativo de Ligo.

---

# **6\. Blindaje Legal y Cumplimiento Normativo**

## **Términos y Condiciones (TyC)**

La activación de cualquier cuenta exigirá la aceptación digital de los TyC con registro de auditoría (almacenando DNI del titular, fecha, hora exacta e IP de origen). El cuerpo del contrato incluirá las siguientes cláusulas esenciales:

* **Naturaleza del Servicio:** Declaración explícita de que la E.I.R.L. es una empresa de desarrollo de software y no constituye una entidad bancaria, financiera o de captación de fondos del público.  
* **Responsabilidad del Usuario:** Declaración jurada de la licitud de los fondos transaccionados, la legitimidad de las mercaderías comercializadas y el cumplimiento individual de sus obligaciones fiscales.  
* **Facultad de Suspensión:** Derecho reservado de la empresa para pausar o cancelar el acceso a la plataforma de forma inmediata ante indicios de uso fraudulento, suplantación o mandato de autoridad competente.  
* **Autorización de Cargo:** Consentimiento expreso para la aplicación del cobro mensual por licenciamiento del software (S/ 20.00).

## **Protección de Datos Personales (Ley N.° 29733\)**

1. **Política de Privacidad:** Publicación y visibilidad de los términos de tratamiento de datos personales en la interfaz de la app.  
2. **Registro Oficial:** Inscripción obligatoria de los bancos de datos administrados por la empresa (titulados "Usuarios Comerciantes" y "Empleados Operativos") ante el Registro Nacional de Protección de Datos Personales del Ministerio de Justicia y Derechos Humanos (MINJUSDH), previniendo contingencias sancionatorias ante la Autoridad Nacional de Protección de Datos Personales (ANPD).

## **Separación Patrimonial y Garantía de No Intermediación**

Verificación técnica continua en la arquitectura de software para asegurar que las cuentas bancarias de la E.I.R.L. solo puedan recibir abonos por concepto de pago de suscripciones (S/ 20.00), impidiendo cualquier enrutamiento directo o indirecto de los fondos provenientes de las ventas diarias de los puestos de mercado.