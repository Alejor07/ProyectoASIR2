# B · Inventario de datos y registro de tratamientos

> Todos los datos de este documento y del CSV son **ficticios**. El registro se elabora conforme al artículo 30 RGPD y debe mantenerse actualizado: cada vez que RyeNyt inicie un tratamiento nuevo o cambie uno existente, hay que anotarlo aquí y revisar si la [política de privacidad](../privacidad.html) sigue coincidiendo.

**Responsable del tratamiento:** RyeNyt, S.L., Calle de la Innovación 12, 09007 Burgos. Contacto de protección de datos: privacidad@ryenyt-ejemplo.es. No hay delegado de protección de datos designado, por los motivos razonados en el [bloque A](A_empresa_y_figuras.md).

## 1. Inventario de datos personales

Antes de registrar los tratamientos conviene saber qué datos entran en RyeNyt, de dónde salen y dónde se guardan:

| Dato | De quién | Origen | Dónde se guarda | Para qué |
|---|---|---|---|---|
| Nombre de usuario | Usuarios de la app | Registro en la aplicación | Base de datos de la aplicación | Identificar la cuenta y firmar calificaciones y reseñas |
| Correo electrónico | Usuarios y suscriptores | Registro y casilla del boletín | Base de datos de la aplicación | Acceso a la cuenta, avisos del servicio y boletín |
| Calificaciones y reseñas | Usuarios de la app | Lo que cada usuario puntúa y escribe | Base de datos de la aplicación | Rankings, recomendaciones e informes agregados |
| Nombre, correo y mensaje | Artistas, sellos y medios | Formulario de contacto de la web | Buzón de contacto | Responder consultas y valorar colaboraciones |
| IP, fecha, página y navegador | Visitantes de la web | Registros automáticos del servidor | Registros de GitHub Pages / AWS | Seguridad y detección de ataques |
| Identificador de cookie y navegación | Visitantes que aceptan | Cookie de analítica, solo con consentimiento | Navegador del visitante | Contar visitas de forma agregada |
| DNI, salario, IBAN de nómina | Empleados | Contrato laboral | Gestión laboral externa (no en MySQL de ASGBD) | Nóminas y gestión de personal |
| Contacto, NIF/CIF e IBAN de empresa | Clientes musicales | Contrato comercial | Gestión comercial/fiscal externa (no en MySQL de ASGBD) | Facturación y gestión de proyectos |

No se tratan categorías especiales de datos (salud, ideología, religión, datos biométricos, etc.) ni datos de menores de forma consciente: el registro en la aplicación exige tener al menos 14 años, la edad que fija el artículo 7 LOPDGDD para consentir por uno mismo en servicios de la sociedad de la información.

## 2. Registro de actividades de tratamiento (art. 30 RGPD)

### Tratamiento 1 · Cuentas y calificaciones

- **Fines:** prestar el servicio de calificación de música, mostrar rankings y recomendaciones e elaborar informes agregados para clientes.
- **Base legal:** ejecución del contrato (art. 6.1.b RGPD).
- **Interesados:** usuarios registrados de la aplicación.
- **Datos:** nombre de usuario, correo electrónico, calificaciones y reseñas.
- **Destinatarios:** encargados de alojamiento (GitHub actualmente, AWS en el futuro). Los clientes musicales solo reciben informes agregados y anónimos.
- **Transferencias internacionales:** posibles a EE. UU. por los encargados, amparadas en el Marco de Privacidad de Datos UE-EE. UU. y en cláusulas contractuales tipo.
- **Conservación:** mientras el usuario mantenga su cuenta. Al cerrarla, se suprimen sus datos y sus reseñas dejan de mostrarse con su nombre de usuario.
- **Medidas de seguridad:** HTTPS, contraseñas guardadas con hash, acceso por roles y copias cifradas (bloque H).

### Tratamiento 2 · Contactos y colaboraciones

- **Fines:** responder consultas de artistas, sellos y medios y valorar propuestas de colaboración.
- **Base legal:** consentimiento y medidas precontractuales (art. 6.1.a y 6.1.b RGPD).
- **Interesados:** personas de contacto de artistas, sellos y medios.
- **Datos:** nombre, correo electrónico y mensaje.
- **Destinatarios:** ninguno, salvo obligación legal. El alojamiento web actúa como encargado.
- **Transferencias internacionales:** las del encargado de alojamiento, como en el tratamiento 1.
- **Conservación:** 1 año si no se llega a colaborar; si hay contrato, pasa al tratamiento 6.
- **Medidas de seguridad:** acceso al buzón limitado al equipo comercial, con segundo factor.

### Tratamiento 3 · Boletín de novedades musicales

- **Fines:** enviar el boletín mensual con los lanzamientos mejor valorados.
- **Base legal:** consentimiento (art. 6.1.a RGPD y art. 21 LSSI-CE). La casilla del formulario está sin marcar y es independiente de la de privacidad.
- **Interesados:** suscriptores del boletín.
- **Datos:** correo electrónico.
- **Destinatarios:** ninguno, salvo obligación legal.
- **Transferencias internacionales:** no previstas.
- **Conservación:** hasta que el suscriptor se dé de baja, con enlace de baja en cada envío.
- **Medidas de seguridad:** lista de suscriptores con acceso restringido y baja inmediata al solicitarla.

### Tratamiento 4 · Seguridad de la web y la aplicación

- **Fines:** proteger el servicio, detectar ataques y calificaciones falsas y resolver incidencias.
- **Base legal:** interés legítimo (art. 6.1.f RGPD, considerando 49).
- **Interesados:** visitantes de la web y usuarios de la aplicación.
- **Datos:** dirección IP, fecha y hora, página visitada y navegador.
- **Destinatarios:** encargados de alojamiento (GitHub / AWS).
- **Transferencias internacionales:** las del encargado de alojamiento, como en el tratamiento 1.
- **Conservación:** 90 días en registros; las copias de seguridad caducan según su retención.
- **Medidas de seguridad:** registros con acceso solo para Plataforma y Datos y revisión de accesos.

### Tratamiento 5 · Analítica web

- **Fines:** medir visitas y páginas vistas de forma agregada para mejorar la web.
- **Base legal:** consentimiento (art. 6.1.a RGPD y art. 22.2 LSSI-CE). La cookie no se instala hasta que el visitante acepta en el banner (bloque E).
- **Interesados:** visitantes que aceptan las cookies de analítica.
- **Datos:** identificador de cookie (`_ryenyt_analytics`) y navegación. En esta web la analítica es simulada y no se envía nada a ningún servidor externo.
- **Destinatarios:** ninguno.
- **Transferencias internacionales:** ninguna.
- **Conservación:** la duración de la cookie, 12 meses, o hasta que se retire el consentimiento desde «Configurar cookies».
- **Medidas de seguridad:** bloqueo previo por defecto y retirada igual de fácil que el consentimiento.

### Tratamiento 6 · Clientes y proyectos

- **Fines:** gestionar la relación comercial con sellos, artistas, festivales y medios: contratos, facturación y proyectos contratados.
- **Base legal:** ejecución del contrato y obligación legal fiscal y contable (art. 6.1.b y 6.1.c RGPD).
- **Interesados:** personas de contacto de los clientes de empresa.
- **Datos:** nombre o razón social, NIF/CIF, correo, teléfono, dirección, IBAN y forma de pago, en la gestión comercial/fiscal interna (separada de la base de datos de la aplicación de ASGBD).
- **Destinatarios:** asesoría fiscal y entidades bancarias, cuando sea necesario para facturar y cobrar.
- **Transferencias internacionales:** no previstas; la base de datos interna se aloja en AWS en subred privada.
- **Conservación:** mientras dure la relación comercial y después los plazos legales de conservación fiscal y contable.
- **Medidas de seguridad:** separación respecto a la base de datos de la aplicación, acceso restringido y mínimo privilegio.

### Tratamiento 7 · Empleados y nóminas

- **Fines:** gestionar contratos, nóminas y la organización interna.
- **Base legal:** ejecución del contrato laboral y obligación legal (art. 6.1.b y 6.1.c RGPD).
- **Interesados:** empleados de ryenyt.
- **Datos:** nombre y apellidos, DNI/NIE, correo corporativo, teléfono, puesto, fecha de alta, salario mensual e IBAN de nómina, en la gestión laboral interna (no se almacenan en la base de datos MySQL de ASGBD).
- **Destinatarios:** asesoría laboral, Seguridad Social, Hacienda y entidad bancaria pagadora.
- **Transferencias internacionales:** no previstas.
- **Conservación:** mientras dure la relación laboral y después los plazos legales aplicables.
- **Medidas de seguridad:** acceso restringido exclusivamente a Administración; fuera de la base de datos de la aplicación.

## 3. Base de datos de clientes ficticios (CSV)

El archivo [`datos/clientes_ficticios.csv`](../datos/clientes_ficticios.csv) contiene 15 clientes ficticios de la aplicación, es decir, usuarios registrados de ejemplo. Sirve para practicar con la estructura de datos sin usar datos reales.

Columnas elegidas y por qué, aplicando el principio de minimización (art. 5.1.c RGPD: solo los datos adecuados, pertinentes y limitados a lo necesario):

| Columna | Para qué sirve |
|---|---|
| `id_cliente` | Identificador interno único; permite relacionar calificaciones sin usar el correo como clave |
| `nombre_usuario` | Nombre visible que firma las calificaciones y reseñas; no hace falta el nombre real |
| `email` | Acceso a la cuenta, recuperación de contraseña y avisos del servicio |
| `fecha_alta` | Saber desde cuándo es usuario, para estadísticas y para aplicar plazos de conservación |
| `plan` | Distinguir usuarios gratuitos y premium, porque el servicio que reciben es distinto |
| `genero_favorito` | Personalizar recomendaciones y rankings por género |

Columnas que **no** se incluyen, a propósito:

- **Teléfono:** no se necesita para calificar música ni para acceder a la cuenta. La plantilla inicial del CSV lo traía y se ha eliminado por minimización.
- **Nombre y apellidos reales, DNI y dirección:** no son necesarios para el servicio; el nombre de usuario basta.
- **Contraseña:** nunca se guarda en claro ni en un CSV; en la aplicación real se guardaría solo su hash en la base de datos.
- **Datos de pago:** los cobraría una pasarela de pago como encargada; RyeNyt no necesita guardar tarjetas.
- **Fecha de nacimiento:** para comprobar la edad mínima basta una declaración al registrarse, sin guardar la fecha exacta.

Todos los correos usan el dominio `ejemplo.es` y los nombres de usuario son inventados, para que ningún dato del CSV corresponda a una persona real.
