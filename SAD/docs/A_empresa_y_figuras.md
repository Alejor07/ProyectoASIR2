# A · Empresa, normativa y figuras del tratamiento

> Todos los datos de la empresa son **ficticios**. Este documento describe la empresa del proyecto intermodular y las figuras que intervienen en el tratamiento de datos personales de su web y su aplicación.

## 1. La empresa: RyeNyt

**RyeNyt** es una aplicación de calificación de música. Los usuarios registrados puntúan canciones y álbumes, escriben reseñas, consultan los rankings de la comunidad y descubren música nueva a partir de las valoraciones de otros usuarios con gustos parecidos.

Además del servicio a usuarios, RyeNyt ofrece a sellos discográficos, artistas, festivales, salas de conciertos y medios musicales fichas verificadas, informes agregados de calificaciones y campañas de descubrimiento de artistas. La base de datos de la aplicación del módulo ASGBD se centra exclusivamente en los datos propios de RyeNyt (usuarios con minimización, calificaciones y reportes de moderación), mientras que el catálogo musical se consulta mediante una API externa.

| Dato | Valor |
|---|---|
| Denominación social | RyeNyt, S.L. |
| Nombre comercial | RyeNyt |
| NIF | B00000000 |
| Domicilio | Calle de la Innovación 12, 09007 Burgos |
| Correo de contacto | contacto@ryenyt-ejemplo.es |
| Correo de protección de datos | privacidad@ryenyt-ejemplo.es |
| Teléfono | 947 555 010 |
| Datos registrales | Registro Mercantil de Burgos, tomo 0000, folio 00, hoja BU-00000 |
| Web | https://alejor07.github.io/ProyectoASIR2/SAD/ |

Estos mismos datos son los que aparecen en el [aviso legal](../aviso-legal.html) y en la [política de privacidad](../privacidad.html), para que la información sea coherente en todo el repositorio.

La empresa se organiza por funciones operativas: Administración, Soporte, Moderación y Analítica (reflejadas en los roles de la base de datos del módulo ASGBD).

### Qué datos personales trata RyeNyt

De forma resumida, RyeNyt trata estos datos personales:

- **Usuarios de la aplicación:** nombre de usuario, correo electrónico, calificaciones y reseñas, para prestar el servicio y elaborar rankings.
- **Contactos y colaboraciones:** nombre, correo y mensaje de artistas, sellos y medios que escriben por el formulario.
- **Boletín:** correo electrónico de quien se suscribe voluntariamente.
- **Seguridad de la web:** dirección IP, fecha, página visitada y navegador, en los registros del servidor.
- **Analítica:** identificador de cookie y navegación, solo si el usuario acepta las cookies de analítica.
- **Gestión interna:** en la base de datos de ASGBD solo se guardan los datos mínimos de los usuarios de la aplicación (`usuario`, `calificacion` y `reporte`), sin almacenar tablas de empleados, nóminas, DNI ni IBAN.

El detalle de cada tratamiento, con su base legal y plazo de conservación, está en el [registro de tratamientos](B_registro_tratamientos.md) (bloque B) y en la [política de privacidad](../privacidad.html) (bloque D).

## 2. Normativa aplicable

| Norma | Qué regula en RyeNyt | Artículos que aplicamos |
|---|---|---|
| **RGPD** — Reglamento (UE) 2016/679, General de Protección de Datos | Todo el tratamiento de datos personales de usuarios, contactos, empleados y clientes | Art. 5 (principios), art. 6 (bases legales), art. 12-22 (derechos), art. 13 (información al recoger datos), art. 25 (protección de datos desde el diseño), art. 28 (encargados), art. 30 (registro de tratamientos), art. 32 (seguridad), art. 33-34 (notificación de brechas), art. 37 (delegado de protección de datos) |
| **LOPDGDD** — Ley Orgánica 3/2018, de Protección de Datos Personales y garantía de los derechos digitales | Adapta el RGPD en España y añade derechos digitales | Art. 11 (información por capas en formularios), art. 34 (supuestos en los que es obligatorio el delegado), derechos digitales del título X |
| **LSSI-CE** — Ley 34/2002, de servicios de la sociedad de la información y de comercio electrónico | La web como servicio de la sociedad de la información: identificación del titular, cookies y comunicaciones comerciales | Art. 10 (datos del titular en el aviso legal), art. 21 (boletín solo con consentimiento previo), art. 22.2 (cookies: información y consentimiento) |
| **Guía sobre el uso de las cookies de la AEPD** | No es una ley, pero es el criterio con el que la Agencia Española de Protección de Datos interpreta el art. 22.2 LSSI-CE y sanciona | Banner con aceptar y rechazar igual de visibles, bloqueo previo de cookies no técnicas, casillas sin premarcar y retirada del consentimiento igual de fácil que darlo (bloque E) |

## 3. Figuras del tratamiento

### Responsable del tratamiento

El responsable es **RyeNyt, S.L.**, porque es quien decide los fines y los medios del tratamiento: decide qué datos pide a los usuarios, para qué los usa (calificaciones, rankings, recomendaciones) y cómo se guardan. Sus obligaciones principales son cumplir los principios del artículo 5 RGPD (licitud, lealtad, transparencia, minimización, exactitud, limitación del plazo y confidencialidad), informar a los usuarios (art. 13), atender sus derechos (art. 12-22) y aplicar medidas de seguridad (art. 32).

No hay corresponsables (art. 26 RGPD): ninguna otra empresa decide junto a RyeNyt los fines del tratamiento. Los sellos y artistas clientes reciben informes agregados y anónimos, no datos personales de los usuarios.

### Encargados del tratamiento (art. 28 RGPD)

Los encargados tratan datos personales por cuenta de RyeNyt y siguiendo sus instrucciones. Con cada uno debe existir un contrato de encargo con el contenido del artículo 28.3 RGPD: objeto, duración, naturaleza y finalidad del tratamiento, tipos de datos, confidencialidad, medidas de seguridad, ayuda con los derechos de los usuarios y devolución o supresión de los datos al terminar el servicio.

| Encargado | Servicio | Datos que trata | Cuándo |
|---|---|---|---|
| GitHub | Alojamiento de la web en GitHub Pages | Registros de acceso (IP, fecha, página, navegador) | Actualmente |
| Amazon Web Services (AWS) | Alojamiento de la web, la aplicación, la base de datos y las copias de seguridad | Datos de usuarios, calificaciones, reseñas y registros | Cuando el proyecto pase a AWS |

La analítica de la web es simulada y propia, así que de momento no hay proveedor de estadísticas que actúe como encargado. Si en el futuro se contratara uno, solo cargaría tras el consentimiento del usuario y se añadiría a esta tabla y a la política de privacidad.

### Destinatarios y cesiones

RyeNyt no cede datos personales a terceros salvo obligación legal. Los informes para sellos, artistas y festivales se elaboran con datos agregados, de los que no se puede identificar a ningún usuario.

### Transferencias internacionales

GitHub y AWS pueden tratar datos en Estados Unidos. Esas transferencias se amparan en el Marco de Privacidad de Datos UE-EE. UU., al que están adheridos ambos proveedores, y en las cláusulas contractuales tipo de la Comisión Europea, como se explica en la política de privacidad.

### Los usuarios

Los usuarios de RyeNyt son los interesados: las personas a las que se refieren los datos. Pueden ejercer los derechos de acceso, rectificación, supresión, oposición, limitación y portabilidad escribiendo a privacidad@ryenyt-ejemplo.es, como se detalla en la política de privacidad y en el ejercicio de derechos del bloque G.

## 4. Delegado de protección de datos

RyeNyt **no ha designado delegado de protección de datos porque no está obligada a ello**.

El artículo 37.1 RGPD obliga a designarlo cuando el tratamiento lo lleva a cabo una autoridad pública, cuando la actividad principal consiste en operaciones que requieren una observación habitual y sistemática de interesados a gran escala, o cuando la actividad principal consiste en tratar a gran escala categorías especiales de datos (salud, ideología, datos biométricos, etc.). El artículo 34 LOPDGDD añade una lista de supuestos en España, como entidades de crédito, aseguradoras, centros sanitarios o empresas de seguridad privada.

RyeNyt no encaja en ninguno de esos supuestos: es una empresa privada pequeña, no trata categorías especiales de datos y su actividad principal es prestar un servicio de calificación de música, no observar sistemáticamente el comportamiento de las personas a gran escala. Las recomendaciones se calculan a partir de las notas que el propio usuario introduce voluntariamente.

Aun así, RyeNyt mantiene un correo específico de protección de datos, privacidad@ryenyt-ejemplo.es, para atender consultas y derechos. Si la aplicación creciera hasta tratar datos de usuarios a gran escala, habría que revisar esta decisión y valorar la designación voluntaria de un delegado.

## 5. Facilita RGPD

La AEPD ofrece **Facilita RGPD**, una herramienta gratuita de autoevaluación pensada para empresas que realizan tratamientos de datos personales de escaso riesgo. A partir de un cuestionario, genera documentos de ayuda como cláusulas informativas para formularios, contratos de encargo y el registro de tratamientos.

Para RyeNyt es una herramienta adecuada como punto de partida, porque sus tratamientos son habituales en una pyme digital (cuentas de usuario, formulario de contacto, boletín y analítica con consentimiento) y no incluyen categorías especiales de datos. Facilita ayuda a no olvidar ningún documento, pero no sustituye el análisis propio: los textos generados hay que adaptarlos a la actividad real de la empresa, como se ha hecho en la política de privacidad y en el registro de tratamientos de este repositorio, y la herramienta no sirve para tratamientos de alto riesgo, que exigirían una evaluación de impacto (art. 35 RGPD).
