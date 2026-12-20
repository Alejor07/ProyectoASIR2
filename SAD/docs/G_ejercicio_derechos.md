# G · Ejercicio de derechos

> La solicitud y la respuesta de este documento son **ficticias**, con un usuario inventado del CSV del bloque B. Sirven como ejemplo de cómo atendería ryenyt una solicitud real.

## 1. Procedimiento para atender los derechos

Los usuarios de ryenyt pueden ejercer los derechos que les reconocen los artículos 15 a 22 RGPD:

| Derecho | Artículo | En qué consiste en ryenyt |
|---|---|---|
| Acceso | 15 | Saber qué datos suyos tratamos y obtener una copia |
| Rectificación | 16 | Corregir datos inexactos, por ejemplo el correo de la cuenta |
| Supresión | 17 | Pedir el borrado de la cuenta, las calificaciones y las reseñas |
| Limitación | 18 | Que conservemos los datos sin usarlos mientras se resuelve una reclamación |
| Portabilidad | 20 | Recibir sus calificaciones y reseñas en un formato estructurado y reutilizable, por ejemplo CSV |
| Oposición | 21 | Oponerse a tratamientos basados en interés legítimo, como los registros de seguridad |
| No ser objeto de decisiones automatizadas | 22 | Las recomendaciones de ryenyt no producen efectos jurídicos ni similares, pero el usuario puede desactivarlas |

### Cómo se presenta una solicitud

- Por correo a **privacidad@ryenyt-ejemplo.es**, indicando el derecho que se ejerce.
- Desde la propia cuenta, para los datos que el usuario puede ver y cambiar directamente: correo, género favorito, baja del boletín y cierre de cuenta.
- Para las cookies, desde «Configurar cookies» en el pie de la web, en cualquier momento y sin necesidad de escribir.

### Cómo la atendemos, paso a paso

1. **Registro.** Cada solicitud se anota con fecha de entrada, derecho ejercido y fecha de respuesta, para poder demostrar que se atendió en plazo (principio de responsabilidad proactiva, art. 5.2 RGPD).
2. **Identidad.** Si la solicitud llega desde el correo de la cuenta, no pedimos nada más. Solo si hay dudas razonables sobre quién la presenta pedimos acreditar la identidad de forma proporcionada (art. 12.6 RGPD); nunca pedimos copia del DNI por defecto.
3. **Búsqueda.** Se localizan los datos del interesado en todos los tratamientos del [registro del bloque B](B_registro_tratamientos.md) que le afecten: cuenta y calificaciones, boletín, registros de seguridad y analítica. Si algún dato lo guarda un encargado (GitHub o AWS), se le pide ayuda conforme al contrato del artículo 28.
4. **Plazo.** Respondemos en el plazo de **un mes** desde la recepción. Si la solicitud es compleja o hay muchas, el plazo puede ampliarse dos meses más, avisando al interesado dentro del primer mes (art. 12.3 RGPD).
5. **Coste.** El ejercicio es **gratuito**. Solo ante solicitudes manifiestamente infundadas o excesivas, por ejemplo repetitivas, se podría cobrar un canon razonable o negarse a actuar, explicándolo (art. 12.5 RGPD).
6. **Respuesta.** Se responde por el mismo medio por el que llegó la solicitud, en lenguaje claro. Si no se atiende, se explican los motivos y se informa del derecho a reclamar ante la Agencia Española de Protección de Datos (www.aepd.es) y ante los tribunales.
7. **Copias de seguridad.** Si se pide la supresión, los datos desaparecen de los sistemas en uso de inmediato y de las copias de seguridad cuando estas caducan según su retención. Si se restaurara una copia anterior, la supresión se volvería a aplicar antes de volver a usar los datos.

## 2. Ejemplo: solicitud ficticia de acceso (art. 15 RGPD)

### La solicitud

> **De:** usuario02@ejemplo.es
> **Para:** privacidad@ryenyt-ejemplo.es
> **Fecha:** 10 de diciembre de 2026
> **Asunto:** Ejercicio del derecho de acceso
>
> Hola:
>
> Soy el usuario «vinilo_azul» de ryenyt. Quiero ejercer mi derecho de acceso y saber qué datos personales míos tratáis, para qué los usáis, a quién se los habéis comunicado y cuánto tiempo los vais a guardar. También quiero una copia de mis datos.
>
> Gracias.

### Comprobaciones internas antes de responder

- La solicitud llega desde el correo asociado a la cuenta, así que no hace falta pedir acreditación adicional.
- Se busca al usuario en el registro de tratamientos: aparece en cuentas y calificaciones, boletín, seguridad y analítica. No aparece en contactos ni en la base de datos interna de empleados y clientes de empresa.
- Se prepara la copia de sus datos: datos de la cuenta, calificaciones y reseñas, suscripción al boletín, registros de seguridad de los últimos 90 días y estado del consentimiento de cookies.

### La respuesta

> **De:** privacidad@ryenyt-ejemplo.es
> **Para:** usuario02@ejemplo.es
> **Fecha:** 18 de diciembre de 2026
> **Asunto:** Respuesta a tu solicitud de acceso
>
> Hola, vinilo_azul:
>
> Respondemos a tu solicitud de acceso del 10 de diciembre de 2026, dentro del plazo de un mes del artículo 12.3 RGPD. El responsable del tratamiento es Ryenyt, S.L., Calle de la Innovación 12, 09007 Burgos, y este es el detalle de tus datos.
>
> **1. Datos de tu cuenta** (tratamiento: cuentas y calificaciones)
>
> - Identificador interno: 2
> - Nombre de usuario: vinilo_azul
> - Correo electrónico: usuario02@ejemplo.es
> - Fecha de alta: 3 de febrero de 2025
> - Plan: premium
> - Género favorito: jazz
> - Contraseña: no la conocemos ni podemos mostrártela; solo guardamos su hash.
>
> Finalidad: prestar el servicio de calificación de música, mostrar rankings y recomendarte música. Base legal: ejecución del contrato (art. 6.1.b RGPD). Conservación: mientras mantengas tu cuenta.
>
> **2. Tus calificaciones y reseñas**
>
> Has valorado 47 canciones y álbumes. Como muestra, tus cinco valoraciones más recientes son:
>
> | Fecha | Obra | Nota | Reseña |
> |---|---|---|---|
> | 2026-12-08 | Álbum de jazz ficticio «Azul de medianoche» | 5 | «El saxo del tercer tema es de otro planeta» |
> | 2026-11-29 | Canción ficticia «Tren de las seis» | 4 | Sin reseña |
> | 2026-11-21 | Álbum ficticio «Cuarteto en directo» | 5 | «Grabación impecable para ser en vivo» |
> | 2026-11-14 | Canción ficticia «Lluvia en el portal» | 3 | «Empieza bien y se desinfla» |
> | 2026-11-02 | Álbum ficticio «Sesiones de otoño» | 4 | Sin reseña |
>
> La copia completa de tus 47 valoraciones va adjunta a este correo en formato CSV, que también te sirve si quieres ejercer la portabilidad.
>
> **3. Boletín de novedades musicales**
>
> Estás suscrito desde el 3 de febrero de 2025, porque marcaste la casilla opcional al registrarte. Base legal: tu consentimiento (art. 6.1.a RGPD y art. 21 LSSI-CE). Puedes darte de baja en cualquier momento desde el enlace de cada envío o respondiendo a este correo; conservaremos tu correo en la lista de bajas para no volver a enviarte nada.
>
> **4. Registros de seguridad**
>
> Guardamos registros de acceso de los últimos 90 días para proteger el servicio. Los más recientes asociados a tu cuenta son:
>
> | Fecha y hora | IP | Acción |
> |---|---|---|
> | 2026-12-09 21:14 | 203.0.113.24 | Inicio de sesión correcto |
> | 2026-12-08 22:03 | 203.0.113.24 | Calificación publicada |
> | 2026-12-01 19:47 | 203.0.113.24 | Inicio de sesión correcto |
>
> Base legal: interés legítimo en la seguridad del servicio (art. 6.1.f RGPD). Los registros se borran a los 90 días.
>
> **5. Cookies y analítica**
>
> El 15 de noviembre de 2026 aceptaste las cookies de analítica en el banner de la web. Tu elección se guarda en la cookie técnica `ryenyt_consent` durante 12 meses y, mientras esté vigente, existe la cookie de analítica `_ryenyt_analytics` en tu navegador. En esta web la analítica es simulada y no se envía información a ningún servidor externo. Puedes retirar el consentimiento en cualquier momento desde «Configurar cookies», en el pie de la web.
>
> **6. Destinatarios y transferencias**
>
> No hemos cedido tus datos a ningún tercero. Solo los tratan por nuestra cuenta los encargados de alojamiento: GitHub, que aloja la web, y Amazon Web Services, donde se alojarán la aplicación y las copias de seguridad. Ambos pueden tratar datos en Estados Unidos, amparados en el Marco de Privacidad de Datos UE-EE. UU. y en cláusulas contractuales tipo. Los sellos y artistas clientes de ryenyt solo reciben informes agregados y anónimos, nunca tus datos.
>
> **7. Copias de seguridad**
>
> Tus datos también están en las copias de seguridad cifradas del servicio, que caducan según su política de retención. Si pidieras la supresión de tu cuenta, tus datos desaparecerían de los sistemas en uso de inmediato y de las copias cuando caduquen, y no se recuperarían si se restaurara una copia anterior.
>
> **8. Tus derechos**
>
> Además del acceso, puedes pedir la rectificación de datos inexactos, la supresión de tu cuenta y tus reseñas, la limitación del tratamiento, la portabilidad de tus valoraciones y oponerte a los tratamientos basados en interés legítimo. Escríbenos a esta misma dirección. Si consideras que no hemos atendido bien tus derechos, puedes presentar una reclamación ante la Agencia Española de Protección de Datos (www.aepd.es).
>
> Un saludo,
> Equipo de privacidad de ryenyt

### Por qué esta respuesta cumple el artículo 15

- Confirma si se tratan datos del interesado y le da acceso a ellos, con copia de los datos en curso de tratamiento (art. 15.1 y 15.3).
- Informa de los fines, las categorías de datos, los destinatarios y encargados, las transferencias internacionales y los plazos de conservación de cada tratamiento (art. 15.1.a, b, c, d y h).
- Explica el origen de los datos: el propio usuario al registrarse y calificar, y los registros automáticos de seguridad (art. 15.1.g).
- Informa de los demás derechos y de la reclamación ante la AEPD (art. 15.1.e y f).
- No muestra la contraseña ni datos de otros usuarios, y la copia no afecta a derechos de terceros (art. 15.4).
- Se responde en 8 días, dentro del plazo de un mes, y de forma gratuita (art. 12.3 y 12.5).
